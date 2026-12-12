#!/usr/bin/env bash
# Renouvelle les secrets de service de la boutique après une fuite d'env.php (incident de décembre 2026) :
# mot de passe MariaDB et mot de passe RabbitMQ de l'utilisateur de la boutique, écrits dans shared/app/etc/env.php,
# puis vide les sessions (Valkey 6381) pour déconnecter toute session volée, et les caches.
#
# Aucun secret n'est affiché ni passé en argument de commande (visible dans `ps` par les autres comptes du VPS) :
# MariaDB le lit sur l'entrée standard, RabbitMQ dans un fichier temporaire (600, rabbitmq), PHP dans une variable
# d'environnement.
# Valkey n'a pas de mot de passe (127.0.0.1 seulement) : rien à renouveler, voir le durcissement du sprint 6.
#
# Préalable : boutique en maintenance, cron de la boutique arrêté. Copie d'env.php avant modification ; en cas
# d'échec après le changement de mot de passe, la copie n'est PAS remise (elle porte l'ancien mot de passe) : relancer
# le script.
# Usage : ssh <vps> 'bash -s' < deploy/serveur/72-rotation-secrets.sh
set -euo pipefail
export LC_ALL=C.UTF-8

BASE=/var/www/madame-aiguille
RUN_USER=madame-aiguille
ENV_PHP="$BASE/shared/app/etc/env.php"
CURRENT="$(readlink -f "$BASE/current")"
COPIE="$BASE/shared/sauvegardes/env.php.avant-rotation-services-$(date +%F-%H%M)"

secret() { openssl rand -base64 48 | tr -d '/+=\n' | cut -c1-32; }
magento() { sudo -u "$RUN_USER" php "$CURRENT/bin/magento" --no-ansi --no-interaction "$@"; }
lire() { sudo -u "$RUN_USER" php -r '$e = require $argv[1]; $v = $e; foreach (explode("/", $argv[2]) as $k) { $v = $v[$k]; } echo $v;' "$ENV_PHP" "$1"; }

magento maintenance:status | grep -q "is enabled" || { echo "ARRÊT : la boutique doit être en maintenance."; exit 1; }
! sudo crontab -u "$RUN_USER" -l >/dev/null 2>&1 || { echo "ARRÊT : arrêter d'abord le cron de la boutique."; exit 1; }

DB_USER="$(lire db/connection/default/username)"
AMQP_USER="$(lire queue/amqp/user)"
sudo cp -a "$ENV_PHP" "$COPIE"
echo "Copie d'env.php : $COPIE"

DB_PASSWORD="$(secret)"
AMQP_PASSWORD="$(secret)"
export DB_PASSWORD AMQP_PASSWORD

# 1. MariaDB (requête lue sur l'entrée standard)
printf "ALTER USER '%s'@'localhost' IDENTIFIED BY '%s';\n" "$DB_USER" "$DB_PASSWORD" | sudo mariadb
echo "MariaDB : mot de passe de « $DB_USER » renouvelé."

# 2. RabbitMQ : `rabbitmqctl change_password` ne lit le mot de passe que sur un terminal (il reste bloqué sur une
#    entrée redirigée, constaté le 12/12). Le nœud RabbitMQ le lit donc dans un fichier temporaire réservé à rabbitmq.
FICHIER="$(sudo mktemp /run/rabbitmq-mdp.XXXXXX)"
sudo chown rabbitmq:rabbitmq "$FICHIER" && sudo chmod 600 "$FICHIER"
printf '%s' "$AMQP_PASSWORD" | sudo tee "$FICHIER" >/dev/null
RESULTAT="$(sudo timeout 60 rabbitmqctl -q eval "{ok, B} = file:read_file(\"$FICHIER\"),
    rabbit_auth_backend_internal:change_password(<<\"$AMQP_USER\">>, B, <<\"rotation-secrets\">>)." || true)"
sudo rm -f "$FICHIER"
[ "$RESULTAT" = "ok" ] || { echo "ARRÊT : RabbitMQ a répondu « $RESULTAT ». env.php n'est pas modifié : relancer le script."; exit 1; }
echo "RabbitMQ : mot de passe de « $AMQP_USER » renouvelé."

# 3. env.php, réécrit au format de Magento
sudo --preserve-env=DB_PASSWORD,AMQP_PASSWORD -u "$RUN_USER" php -r '
    require $argv[2] . "/vendor/autoload.php";
    $env = require $argv[1];
    $env["db"]["connection"]["default"]["password"] = getenv("DB_PASSWORD");
    $env["queue"]["amqp"]["password"] = getenv("AMQP_PASSWORD");
    $contenu = (new \Magento\Framework\App\DeploymentConfig\Writer\PhpFormatter())->format($env);
    file_put_contents($argv[1] . ".nouveau", $contenu, LOCK_EX) !== false || exit(1);
    rename($argv[1] . ".nouveau", $argv[1]) || exit(1);
' "$ENV_PHP" "$CURRENT"
sudo chmod 600 "$ENV_PHP"
unset DB_PASSWORD AMQP_PASSWORD
echo "env.php mis à jour."

# 4. PHP-FPM relu (OPcache), contrôles
sudo systemctl reload php8.5-fpm
magento setup:db:status >/dev/null && echo "MariaDB : connexion de la boutique OK."
sudo -u "$RUN_USER" php -r '
    require $argv[2] . "/vendor/autoload.php";
    $q = (require $argv[1])["queue"]["amqp"];
    $c = new \PhpAmqpLib\Connection\AMQPStreamConnection($q["host"], $q["port"], $q["user"], $q["password"], $q["virtualhost"] ?? "/");
    $c->close();
    echo "RabbitMQ : connexion de la boutique OK.\n";
' "$ENV_PHP" "$CURRENT"

# 5. Sessions (toute session volée devient inutilisable) et caches
SESSIONS_PORT="$(lire session/redis/port)"
SESSIONS_DB="$(lire session/redis/database)"
valkey-cli -p "$SESSIONS_PORT" -n "$SESSIONS_DB" FLUSHDB >/dev/null
echo "Sessions vidées (Valkey $SESSIONS_PORT, base $SESSIONS_DB) : tout le monde est déconnecté."
magento cache:flush >/dev/null
echo "Caches vidés. Rotation des secrets de service terminée."
