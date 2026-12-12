#!/usr/bin/env bash
# Conserve 90 jours de journaux : accès et erreurs nginx (tous les sites du VPS), journaux de Magento.
#
# Avant ce script : 14 jours pour nginx (réglage d'Ubuntu), 8 semaines pour Magento. L'incident de décembre 2026 a
# montré que 14 jours ne suffisent pas : une tentative d'exploitation du 19/11 est restée dans le journal de Magento,
# mais les requêtes HTTP correspondantes avaient déjà disparu, ce qui empêchait de savoir si elle avait réussi.
# Coût : quelques dizaines de Mo compressés.
#
# Copie, contrôle (logrotate -d), retour arrière ; rejouable.
# Usage : ssh <vps> 'bash -s' < deploy/serveur/71-conservation-journaux.sh
set -euo pipefail

NGINX=/etc/logrotate.d/nginx
MAGENTO=/etc/logrotate.d/madame-aiguille
# Copies hors de /etc/logrotate.d/ : logrotate lit tous les fichiers de ce dossier, une copie y créerait des entrées
# en double (« duplicate log entry ») et ferait échouer chaque passage
COPIES=/var/backups/logrotate
sudo install -d -m 0755 "$COPIES"
for ancienne in /etc/logrotate.d/*.avant-conservation; do
    [ -e "$ancienne" ] || continue
    sudo mv "$ancienne" "$COPIES/"
    echo "Copie déplacée hors de /etc/logrotate.d/ : $COPIES/$(basename "$ancienne")"
done

retenir() { # fichier, motif actuel, remplacement
    local conf="$1" avant="$2" apres="$3" copie="$COPIES/$(basename "$1").avant-conservation"
    if sudo grep -qE "^\s*$apres\s*$" "$conf"; then
        echo "$conf : déjà réglé ($apres)."
        return
    fi
    sudo grep -qE "^\s*$avant\s*$" "$conf" || { echo "ARRÊT : « $avant » introuvable dans $conf"; exit 1; }
    sudo cp "$conf" "$copie"
    sudo sed -i -E "s/^(\s*)$avant\s*$/\1$apres/" "$conf"
    if ! sudo logrotate -d "$conf" >/dev/null 2>&1; then
        sudo cp "$copie" "$conf"
        echo "ARRÊT : $conf invalide, copie d'origine remise en place."
        exit 1
    fi
    echo "$conf : $avant → $apres (copie : $copie)."
}

# nginx : rotation quotidienne, 90 fichiers
retenir "$NGINX" "rotate 14" "rotate 90"
# Magento : rotation hebdomadaire, 13 semaines
retenir "$MAGENTO" "rotate 8" "rotate 13"

if sudo logrotate -d /etc/logrotate.conf 2>&1 | grep -qi "duplicate log entry"; then
    echo "ATTENTION : entrées en double dans la configuration de logrotate (logrotate -d /etc/logrotate.conf)."
    exit 1
fi

# Hors /etc/logrotate.d/ : un paquet nginx mis à jour peut proposer de remplacer son fichier ; garder la version
# locale (réponse « N » à dpkg ; unattended-upgrades la garde d'office).
echo "Conservation des journaux : 90 jours."
