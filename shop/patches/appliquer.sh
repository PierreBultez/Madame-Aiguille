#!/usr/bin/env bash
# Applique les correctifs de sécurité isolés d'Adobe à vendor/ et aux fichiers racine (nginx.conf.sample, lib/,
# pub/errors/), dans l'ordre de ORDRE ci-dessous. Lancé par Composer après chaque install/update (scripts de
# shop/composer.json), donc aussi pendant le build de GitHub Actions.
#
# Pourquoi : pour Magento Open Source 2.4.9, Adobe ne publie pas de version corrigée par Composer ; les correctifs
# sont des patchs mensuels (249-AAAA-MM-001-CE) et des hotfixes (VULN-*) à appliquer depuis la racine (patch -p1).
# Sources : repo.magento.com/patch/ (clés Marketplace), on ne garde que la partie Open Source (-CE).
#
# Fichier par fichier : on cherche le dernier patch déjà en place, puis on applique les suivants dans l'ordre ; un
# patch qui ne s'applique pas → ÉCHEC (le build s'arrête).
# Le contrôle fichier par fichier tient compte de magento2-base, qui recopie à chaque installation les fichiers racine
# d'origine alors que vendor/ reste patché.
#
# Ajouter un patch : le copier dans patches/adobe/, l'ajouter à la fin de ORDRE, consigner la source et le bulletin
# dans docs/guide-exploitation.md (§8). Retirer un patch : seulement quand la version de Magento qui l'inclut est en place.
set -euo pipefail

ORDRE=(
    249-2026-07-001-CE.patch   # juillet 2026, APSB26-73 (PolyShell, CVE-2026-48356)
    249-2026-08-001-CE.patch   # août 2026, APSB26-92 (CVE-2026-71362)
    249-2026-09-001-CE.patch   # septembre 2026, APSB26-138
    VULN-39341_249.patch       # hotfix du 07/09/2026, APSB26-146 (StyleSmuggler, CVE-2026-75650)
    249-2026-10-001-CE.patch   # octobre 2026, APSB26-153 (BlockStrap, CVE-2026-103849)
)

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOSSIER="$RACINE/patches/adobe"
TRAVAIL="$(mktemp -d)"
trap 'rm -rf "$TRAVAIL"' EXIT
cd "$RACINE"

command -v patch >/dev/null || { echo "ÉCHEC : la commande « patch » est introuvable."; exit 1; }

# 1. Découpage de tous les patchs, dans l'ordre, en un morceau par fichier touché
n=0
declare -A MORCEAUX   # fichier cible → liste ordonnée des morceaux
declare -a CIBLES     # fichiers cibles, dans l'ordre de première apparition
for nom in "${ORDRE[@]}"; do
    source="$DOSSIER/$nom"
    [ -f "$source" ] || { echo "ÉCHEC : patch introuvable : $source"; exit 1; }
    avant=$n
    n=$(awk -v d="$TRAVAIL" -v n="$n" -v nom="$nom" '
        /^diff --git /{n++; f=sprintf("%s/%05d.diff", d, n); print nom > (f ".nom")}
        n{print > f}
        END{print n}' "$source")
    for ((i = avant + 1; i <= n; i++)); do
        morceau="$(printf '%s/%05d.diff' "$TRAVAIL" "$i")"
        cible="$(sed -n '1s#^diff --git a/\([^ ]*\) b/.*#\1#p' "$morceau")"
        [ -n "${MORCEAUX[$cible]+x}" ] || CIBLES+=("$cible")
        MORCEAUX[$cible]="${MORCEAUX[$cible]:-} $morceau"
    done
done

# 2. Fichier par fichier : le dernier morceau déjà appliqué, puis application des suivants dans l'ordre
appliques=0; deja=0
for cible in "${CIBLES[@]}"; do
    read -r -a liste <<< "${MORCEAUX[$cible]}"
    fait=0
    for ((j = ${#liste[@]}; j >= 1; j--)); do
        if patch -p1 -R --dry-run -s -f < "${liste[j-1]}" >/dev/null 2>&1; then fait=$j; break; fi
    done
    deja=$((deja + fait))
    for ((i = fait; i < ${#liste[@]}; i++)); do
        morceau="${liste[i]}"
        if ! patch -p1 --dry-run -s -f < "$morceau" >/dev/null 2>&1; then
            echo "ÉCHEC : $(cat "$morceau.nom") ne s'applique pas à $cible (fichier modifié, ou version de Magento différente)."
            exit 1
        fi
        patch -p1 -s -f --no-backup-if-mismatch < "$morceau" >/dev/null
        appliques=$((appliques + 1))
    done
done
echo "Patchs Adobe : ${#ORDRE[@]} patchs, ${#CIBLES[@]} fichiers ; $appliques corrections appliquées maintenant, $deja déjà en place."
