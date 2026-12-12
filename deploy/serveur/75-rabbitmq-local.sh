#!/usr/bin/env bash
# RabbitMQ n'écoute plus qu'en local (incident de décembre 2026, constat du sprint 0).
#
# Pourquoi il écoutait partout : aucun fichier de configuration (/etc/rabbitmq ne contenait que enabled_plugins),
# donc les réglages par défaut — AMQP 5672, interface web 15672, distribution Erlang 25672 et epmd 4369 sur toutes les
# interfaces. Rien ne l'exige : la boutique est le seul client (vhost /madame-aiguille, 127.0.0.1:5672), les sites
# Laravel utilisent Valkey ou la base, et l'interface web n'a aucun compte. Seul le pare-feu ufw les protégeait.
#
# Ce script :
# - AMQP sur 127.0.0.1:5672 seulement (/etc/rabbitmq/rabbitmq.conf) ;
# - interface web (plugin rabbitmq_management, port 15672) désactivée ;
# - distribution Erlang et epmd sur la boucle locale : 127.0.1.1, l'adresse du nom du serveur dans /etc/hosts, que
#   rabbitmqctl utilise pour joindre le nœud ;
# - contrôle (rabbitmqctl, connexion de la boutique, ports) et retour arrière automatique en cas d'échec.
# Coupure de RabbitMQ de quelques secondes (redémarrage) ; les consommateurs Magento repartent avec le cron.
# Usage : ssh <vps> 'bash -s' < deploy/serveur/75-rabbitmq-local.sh
set -euo pipefail
export LC_ALL=C.UTF-8

BASE=/var/www/madame-aiguille
COPIES=/var/backups/rabbitmq-avant-local-$(date +%F-%H%M)
HOTE_LOCAL="$(getent hosts "$(hostname)" | awk '{print $1; exit}')"

case "$HOTE_LOCAL" in
    127.*) ;;
    *) echo "ARRÊT : le nom du serveur ne pointe pas sur une adresse locale ($HOTE_LOCAL) : distribution non restreinte."; exit 1 ;;
esac
IFS=. read -r a b c d <<<"$HOTE_LOCAL"

sudo install -d -m 700 "$COPIES"
sudo cp -a /etc/rabbitmq/. "$COPIES/"
echo "Copie de /etc/rabbitmq : $COPIES"

retour_arriere() {
    echo "Échec : retour à la configuration d'origine."
    sudo rm -f /etc/rabbitmq/rabbitmq.conf /etc/rabbitmq/rabbitmq-env.conf /etc/systemd/system/epmd.socket.d/local.conf
    sudo cp -a "$COPIES/." /etc/rabbitmq/
    sudo systemctl daemon-reload
    sudo systemctl stop rabbitmq-server epmd.service epmd.socket || true
    sudo systemctl start epmd.socket rabbitmq-server || true
    exit 1
}

sudo tee /etc/rabbitmq/rabbitmq.conf >/dev/null <<'EOF'
# Madame Aiguille — deploy/serveur/75-rabbitmq-local.sh : AMQP local seulement (seul client : la boutique)
listeners.tcp.local = 127.0.0.1:5672
EOF
sudo tee /etc/rabbitmq/rabbitmq-env.conf >/dev/null <<EOF
# Madame Aiguille — deploy/serveur/75-rabbitmq-local.sh : distribution Erlang et epmd sur la boucle locale
ERL_EPMD_ADDRESS=127.0.0.1,$HOTE_LOCAL
SERVER_ADDITIONAL_ERL_ARGS="-kernel inet_dist_use_interface {$a,$b,$c,$d}"
EOF
echo '[].' | sudo tee /etc/rabbitmq/enabled_plugins >/dev/null   # interface web désactivée
sudo chown root:rabbitmq /etc/rabbitmq/rabbitmq.conf /etc/rabbitmq/rabbitmq-env.conf /etc/rabbitmq/enabled_plugins
sudo chmod 644 /etc/rabbitmq/rabbitmq.conf /etc/rabbitmq/rabbitmq-env.conf /etc/rabbitmq/enabled_plugins

# epmd est lancé par systemd (epmd.socket, *:4369)
sudo install -d /etc/systemd/system/epmd.socket.d
sudo tee /etc/systemd/system/epmd.socket.d/local.conf >/dev/null <<EOF
[Socket]
ListenStream=
ListenStream=127.0.0.1:4369
ListenStream=$HOTE_LOCAL:4369
EOF
sudo systemctl daemon-reload
sudo systemctl stop rabbitmq-server
sudo systemctl stop epmd.service epmd.socket   # epmd garde le port tant que le service tourne
sudo systemctl start epmd.socket
sudo systemctl start rabbitmq-server || retour_arriere

for _ in $(seq 1 30); do sudo rabbitmqctl -q status >/dev/null 2>&1 && break; sleep 2; done
sudo rabbitmqctl -q status >/dev/null 2>&1 || retour_arriere
echo "RabbitMQ : nœud joignable par rabbitmqctl."

CURRENT="$(readlink -f "$BASE/current")"
sudo -u madame-aiguille php -r '
    require $argv[2] . "/vendor/autoload.php";
    $q = (require $argv[1])["queue"]["amqp"];
    (new \PhpAmqpLib\Connection\AMQPStreamConnection($q["host"], $q["port"], $q["user"], $q["password"], $q["virtualhost"] ?? "/"))->close();
' "$BASE/shared/app/etc/env.php" "$CURRENT" || retour_arriere
echo "RabbitMQ : connexion de la boutique OK."

echo "Ports d'écoute (attendu : 127.0.0.1 ou $HOTE_LOCAL uniquement, plus de 15672) :"
sudo ss -ltnp | grep -E ':(5672|15672|25672|4369) ' | awk '{print "  " $4}'
if sudo ss -ltn | grep -E ':(5672|15672|25672|4369) ' | awk '{print $4}' | grep -qvE '^(127\.|\[::1\])'; then
    echo "ATTENTION : un port écoute encore hors de la boucle locale (voir ci-dessus)."
fi
echo "Terminé."
