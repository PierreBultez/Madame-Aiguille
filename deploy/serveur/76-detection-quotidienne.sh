#!/usr/bin/env bash
# Détection quotidienne d'une compromission de la boutique (incident de décembre 2026) : installe
# /usr/local/sbin/madame-aiguille-detection et le lance chaque jour à 06:40 (/etc/cron.d/madame-aiguille-detection).
#
# Contrôles, sur les dernières 24 h ou par rapport à l'état attendu :
#  1. scripts (.php, .phtml, .phar…) sous shared/pub/media ou shared/var (aucun en temps normal) ;
#  2. fichiers du code en ligne appartenant au pool PHP ou modifiés après la bascule ;
#  3. code injecté dans les journaux Magento (<?, eval(, base64_decode(, system(…) — signature de StyleSmuggler ;
#  4. comptes administrateurs créés, supprimés ou modifiés depuis la veille ; intégrations OAuth créées ;
#  5. <script> ou <iframe> dans les blocs, pages et configuration design/* modifiés ;
#  6. crontab du pool différente de la seule ligne cron:run ; processus du pool hors PHP-FPM et Magento.
# Alerte → email immédiat. Chaque lundi, un email « RAS » prouve que la détection tourne : son absence est une alerte.
#
# Envoi : SMTP Brevo par curl, identifiants dans /root/.config/madame-aiguille-detection (600, hors dépôt),
# créés par la commande « identifiants » de deploy/serveur/README.md. Rien n'est envoyé sans eux (journal seul).
# Usage : ssh <vps> 'bash -s' < deploy/serveur/76-detection-quotidienne.sh   (rejouable)
set -euo pipefail

sudo tee /usr/local/sbin/madame-aiguille-detection >/dev/null <<'DETECTION'
#!/usr/bin/env bash
# Installé par deploy/serveur/76-detection-quotidienne.sh — ne pas modifier ici.
set -uo pipefail
export LC_ALL=C.UTF-8
BASE=/var/www/madame-aiguille
POOL=madame-aiguille
CURRENT="$(readlink -f "$BASE/current")"
ENV_PHP="$BASE/shared/app/etc/env.php"
IDENT=/root/.config/madame-aiguille-detection
JOURNAL=/var/log/madame-aiguille-detection.log
ALERTES=()
alerte() { ALERTES+=("$1"); }

# 1. Scripts dans les dossiers inscriptibles par le pool
while IFS= read -r f; do alerte "Script dans un dossier inscriptible : $f"; done < <(
    find "$BASE/shared/pub/media" "$BASE/shared/var" -type f \
        \( -iname '*.php' -o -iname '*.php[0-9]' -o -iname '*.phtml' -o -iname '*.phar' -o -iname '*.pht' \) 2>/dev/null | head -20)

# 2. Code en ligne : rien ne doit appartenir au pool, rien ne doit avoir changé après la bascule (+10 min)
while IFS= read -r f; do alerte "Fichier du code appartenant au pool PHP : $f"; done < <(
    find "$CURRENT" -path "$CURRENT/var" -prune -o -path "$CURRENT/pub/media" -prune -o -path "$CURRENT/generated" -prune \
        -o -user "$POOL" -type f -print 2>/dev/null | head -20)
REPERE="$(mktemp)"; touch -d "@$(( $(stat -c %Y "$CURRENT") + 600 ))" "$REPERE"
while IFS= read -r f; do alerte "Fichier du code modifié après la bascule : $f"; done < <(
    find "$CURRENT" -path "$CURRENT/var" -prune -o -path "$CURRENT/pub/media" -prune -o -path "$CURRENT/generated" -prune \
        -o -path "$CURRENT/pub/static" -prune -o -path "$CURRENT/app/etc" -prune -o -type f -newer "$REPERE" -print 2>/dev/null | head -20)
rm -f "$REPERE"

# 3. Code injecté dans les journaux Magento des dernières 24 h
for j in system.log exception.log debug.log; do
    f="$BASE/shared/var/log/$j"
    [ -f "$f" ] || continue
    n="$(find "$f" -mmin -1500 -print -quit | xargs -r grep -cE '<\?(php|=)|eval\(|base64_decode\(|system\(|passthru\(|shell_exec\(|assert\(' 2>/dev/null || true)"
    [ "${n:-0}" -gt 0 ] && alerte "$n ligne(s) avec du code PHP dans $j (signature d'injection) : grep -nE '<\\?|eval\\(' $f"
done

# 4 et 5. Base : comptes, intégrations, contenus modifiés depuis 24 h
DB="$(sudo -u "$POOL" php -r '$e = require $argv[1]; echo $e["db"]["connection"]["default"]["dbname"];' "$ENV_PHP")"
q() { mariadb -N "$DB" -e "$1" 2>/dev/null; }
J="NOW() - INTERVAL 1 DAY"
# Comptes administrateurs : empreinte (identifiant, email, mot de passe, état, rôle) comparée à celle de la veille.
# La date « modified » ne sert pas : elle change à chaque connexion.
ETAT=/var/lib/madame-aiguille-detection; install -d -m 700 "$ETAT"
ADMINS="$(q "SELECT u.username, SHA2(CONCAT_WS('|', u.user_id, u.email, u.password, u.is_active, IFNULL(r.parent_id, '')), 256)
             FROM admin_user u LEFT JOIN authorization_role r ON r.user_id = u.user_id AND r.user_type = '2' ORDER BY u.username")"
if [ -z "$ADMINS" ]; then
    alerte "Lecture des comptes administrateurs impossible (base injoignable ?)"
elif [ -f "$ETAT/admins" ]; then
    while IFS= read -r u; do [ -n "$u" ] && alerte "Compte administrateur créé, supprimé ou modifié (email, mot de passe, état ou rôle) : $u"; done < <(
        diff <(cat "$ETAT/admins") <(printf '%s\n' "$ADMINS") | sed -n 's/^[<>] \([^\t]*\)\t.*/\1/p' | sort -u)
fi
[ -n "$ADMINS" ] && printf '%s\n' "$ADMINS" > "$ETAT/admins"
while IFS=$'\t' read -r n c; do [ -n "$n" ] && alerte "Intégration ou consommateur OAuth créé : $n ($c)"; done < <(
    q "SELECT name, created_at FROM integration WHERE created_at > $J OR updated_at > $J
       UNION ALL SELECT name, created_at FROM oauth_consumer WHERE created_at > $J OR updated_at > $J")
while IFS=$'\t' read -r t id; do [ -n "$t" ] && alerte "<script> ou <iframe> dans $t modifié depuis 24 h : $id"; done < <(
    q "SELECT 'bloc CMS', identifier FROM cms_block WHERE update_time > $J AND content REGEXP '<(script|iframe)'
       UNION ALL SELECT 'page CMS', identifier FROM cms_page WHERE update_time > $J AND content REGEXP '<(script|iframe)'
       UNION ALL SELECT 'configuration', path FROM core_config_data WHERE updated_at > $J AND path LIKE 'design/%' AND value REGEXP '<(script|iframe)'")

# 6. Crontab et processus du pool
CRON="$(crontab -u "$POOL" -l 2>/dev/null | grep -v '^\s*#' | grep -v '^\s*$')"
[ "$(printf '%s\n' "$CRON" | grep -c .)" -eq 1 ] && printf '%s' "$CRON" | grep -q 'bin/magento cron:run' \
    || alerte "Crontab du pool inattendue : $(printf '%s' "$CRON" | tr '\n' '|' | cut -c1-300)"
while IFS= read -r p; do alerte "Processus inattendu du pool : $p"; done < <(
    ps -u "$POOL" -o pid=,args= | grep -vE 'php-fpm|bin/magento|/bin/sh -c .*bin/magento|grep -v' | head -10)

# Rapport
HOTE="$(hostname)"; DATE="$(date '+%d/%m/%Y %H:%M')"
if [ "${#ALERTES[@]}" -gt 0 ]; then
    SUJET="[ALERTE] Madame Aiguille : ${#ALERTES[@]} signe(s) de compromission"
    CORPS="$(printf 'Détection du %s sur %s.\n\n' "$DATE" "$HOTE"; printf -- '- %s\n' "${ALERTES[@]}";
             printf '\nProcédure : guide-exploitation.md §9 « Procédure d incident de sécurité ». Ne rien supprimer avant copie.\n')"
elif [ "$(date +%u)" = 1 ] || [ "${1:-}" = --test ]; then
    SUJET="Madame Aiguille : détection quotidienne, rien à signaler"
    CORPS="Détection du $DATE sur $HOTE : aucun signe de compromission. (Email du lundi : son absence signifie que la détection ne tourne plus.)"
else
    echo "$DATE RAS" >> "$JOURNAL"; exit 0
fi
printf '%s %s\n' "$DATE" "$SUJET" >> "$JOURNAL"
if [ -r "$IDENT" ]; then
    # shellcheck disable=SC1090
    . "$IDENT"   # SMTP_USER, SMTP_PASS, DESTINATAIRE
    N="$(mktemp)"; chmod 600 "$N"
    printf 'machine smtp-relay.brevo.com login %s password %s\n' "$SMTP_USER" "$SMTP_PASS" > "$N"
    # Expéditeur déjà validé dans Brevo (celui de la boutique) : une autre adresse est acceptée puis bloquée
    EXP=contact@madame-aiguille.fr
    SUJET_MIME="=?UTF-8?B?$(printf '%s' "$SUJET" | base64 -w0)?="
    printf 'From: Serveur Madame Aiguille <%s>\r\nTo: %s\r\nSubject: %s\r\nDate: %s\r\nMessage-ID: <%s.detection@madame-aiguille.fr>\r\nMIME-Version: 1.0\r\nContent-Type: text/plain; charset=UTF-8\r\nContent-Transfer-Encoding: 8bit\r\n\r\n%s\r\n' \
        "$EXP" "$DESTINATAIRE" "$SUJET_MIME" "$(LC_ALL=C date -R)" "$(date +%s%N)" "$CORPS" \
        | curl -sS --max-time 30 --url smtp://smtp-relay.brevo.com:587 --ssl-reqd \
        --netrc-file "$N" --mail-from "$EXP" --mail-rcpt "$DESTINATAIRE" --upload-file - \
        && echo "$DATE email accepté par Brevo pour $DESTINATAIRE" >> "$JOURNAL" \
        || echo "$DATE ÉCHEC de l'envoi de l'email" >> "$JOURNAL"
    rm -f "$N"
else
    echo "$DATE identifiants SMTP absents : email non envoyé" >> "$JOURNAL"
fi
[ "${#ALERTES[@]}" -eq 0 ]
DETECTION
sudo chmod 750 /usr/local/sbin/madame-aiguille-detection
sudo chown root:root /usr/local/sbin/madame-aiguille-detection

echo '40 6 * * * root /usr/local/sbin/madame-aiguille-detection >/dev/null 2>&1' | sudo tee /etc/cron.d/madame-aiguille-detection >/dev/null
sudo chmod 644 /etc/cron.d/madame-aiguille-detection
sudo touch /var/log/madame-aiguille-detection.log && sudo chmod 640 /var/log/madame-aiguille-detection.log

echo "Installé : /usr/local/sbin/madame-aiguille-detection, chaque jour à 06:40."
if sudo test -r /root/.config/madame-aiguille-detection; then
    echo "Essai (email « rien à signaler » ou alerte) :"
    sudo /usr/local/sbin/madame-aiguille-detection --test && echo "  aucun signe de compromission" || echo "  ALERTE : voir l'email et /var/log/madame-aiguille-detection.log"
    sudo tail -2 /var/log/madame-aiguille-detection.log
else
    echo "Identifiants SMTP absents : créer /root/.config/madame-aiguille-detection (commande « identifiants » du README), puis relancer ce script pour l'essai."
fi
