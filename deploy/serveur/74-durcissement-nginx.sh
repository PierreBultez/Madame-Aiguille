#!/usr/bin/env bash
# Durcissement nginx de la boutique (incident de décembre 2026), en réinstallant le gabarit versionné
# deploy/serveur/nginx/madame-aiguille.conf :
# - limitation de débit de /rest et /graphql (5 requêtes/s par IP, pointes de 30, sinon 429) ;
# - second barrage avant Varnish : aucun script (.php, .phtml, .phar…) sous /media/ ou /static/ (404).
#
# Copie de la configuration en place, nginx -t, retour arrière automatique en cas d'échec ; rejouable.
# Le gabarit doit être à côté du script (commande « gabarits » de deploy/serveur/README.md) :
#   tar -C deploy -cz . | ssh <vps> 'D=$(mktemp -d) && tar -C "$D" -xz && bash "$D/serveur/74-durcissement-nginx.sh"; rm -rf "$D"'
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
GABARIT="$HERE/nginx/madame-aiguille.conf"
CONF=/etc/nginx/sites-available/madame-aiguille
COPIE="/etc/nginx/madame-aiguille.conf.avant-durcissement-$(date +%F-%H%M)"
DOMAINE=madame-aiguille.fr

[ -f "$GABARIT" ] || { echo "ARRÊT : gabarit introuvable ($GABARIT) — lancer avec la commande « gabarits »."; exit 1; }
grep -q "zone=madame_aiguille_api" "$GABARIT" || { echo "ARRÊT : gabarit sans limitation de débit (dépôt pas à jour ?)."; exit 1; }

statut() { curl -s -o /dev/null -w '%{http_code}' --max-time 15 --resolve "$DOMAINE:443:127.0.0.1" "https://$DOMAINE$1"; }

AVANT_ACCUEIL="$(statut /)"
AVANT_ADMIN_SNIPPET="$(sudo grep -c 'snippets/madame-aiguille-admin' "$CONF" || true)"

if sudo cmp -s "$GABARIT" "$CONF"; then
    echo "Configuration déjà à jour : rien à installer."
else
    sudo cp -a "$CONF" "$COPIE"
    sudo install -m 0644 "$GABARIT" "$CONF"
    if ! sudo nginx -t 2>&1 | tail -2; then
        sudo cp -a "$COPIE" "$CONF"
        echo "ARRÊT : configuration nginx invalide, copie d'origine remise en place ($COPIE)."
        exit 1
    fi
    sudo nginx -t -q || { sudo cp -a "$COPIE" "$CONF"; echo "ARRÊT : nginx -t en échec, copie remise."; exit 1; }
    sudo systemctl reload nginx
    echo "Gabarit installé (copie de l'ancienne configuration : $COPIE)."
fi

sleep 1
echo "Contrôles :"
printf '  accueil                       %s (avant : %s)\n' "$(statut /)" "$AVANT_ACCUEIL"
printf '  administration protégée       %s inclusion(s) du fichier d accès (avant : %s)\n' \
    "$(sudo grep -c 'snippets/madame-aiguille-admin' "$CONF" || true)" "$AVANT_ADMIN_SNIPPET"
printf '  /media/x.php                  %s (attendu 404)\n' "$(statut /media/x.php)"
printf '  /static/x.phtml               %s (attendu 404)\n' "$(statut /static/x.phtml)"
printf '  /rest/V1/directory/currency   %s (attendu 200)\n' "$(statut /rest/V1/directory/currency)"
# 80 requêtes simultanées depuis le serveur (en série, la limite se recharge entre deux) : au-delà de la pointe de 30,
# nginx doit répondre 429
CODES="$(seq 1 80 | xargs -P 40 -I{} curl -s -o /dev/null -w '%{http_code}\n' --max-time 15 \
    --resolve "$DOMAINE:443:127.0.0.1" "https://$DOMAINE/rest/V1/directory/currency" | sort | uniq -c | xargs)"
echo "  rafale de 80 sur /rest        $CODES (attendu : une trentaine de 200, le reste en 429)"
if [ "$(statut /)" != 200 ]; then
    echo "ATTENTION : l'accueil ne répond plus 200. Retour arrière : sudo cp $COPIE $CONF && sudo nginx -t && sudo systemctl reload nginx"
fi
echo "Terminé."
