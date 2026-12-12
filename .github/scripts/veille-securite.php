<?php
/**
 * Veille de sécurité hebdomadaire (workflow « Veille sécurité ») : rassemble trois sources et sort en erreur (code 1)
 * dès qu'une action est requise. N'affiche aucun secret.
 *
 *  1. Registre d'Adobe (`vendor/bin/patch-status --no-cache`) : un patch publié par Adobe et absent de
 *     shop/patches/appliquer.sh, ou une CVE suivie qui n'est pas « PROTECTED » ni « NOT_APPLICABLE ».
 *  2. Catalogue KEV de la CISA (failles **exploitées**) : toute entrée « Adobe Commerce / Magento » qui n'est pas
 *     couverte par le registre d'Adobe. Les entrées antérieures à 2.4.9, corrigées dans la version de base, sont
 *     listées dans CORRIGEES_DANS_LA_BASE avec leur justification.
 *  3. `composer audit` (avis de sécurité sur les dépendances, sauf exceptions justifiées dans composer.json).
 *  4. Information : une version 2.4.9-pN publiée par Adobe (correctifs livrés par Composer) est signalée.
 *
 * Usage : php veille-securite.php <patch-status.json> <kev.json> <audit.json> [<versions.txt>] > rapport.md
 * `composer audit --format=json` ne liste pas les avis ignorés : un rapport vide (« advisories »: []) est sain.
 */

declare(strict_types=1);

/** KEV « Commerce and Magento » antérieurs à 2.4.9, corrigés dans le code de base de cette version. */
const CORRIGEES_DANS_LA_BASE = [
    'CVE-2022-24086' => 'TrojanOrders, corrigée en 2.4.3-p2 / 2.4.4',
    'CVE-2024-34102' => 'CosmicSting, corrigée en 2.4.7-p1',
    'CVE-2025-54236' => 'SessionReaper, corrigée en 2.4.8-p3 et dans la base 2.4.9',
];

[$script, $fichierStatut, $fichierKev, $fichierAudit] = $argv + [null, null, null, null];
$fichierVersions = $argv[4] ?? null;
if ($fichierAudit === null) {
    fwrite(STDERR, "Usage : php veille-securite.php <patch-status.json> <kev.json> <audit.json> [<versions.txt>]\n");
    exit(2);
}

$lire = static fn (string $f): array => json_decode((string) file_get_contents($f), true, flags: JSON_THROW_ON_ERROR);
$statut = $lire($fichierStatut);
$kev = $lire($fichierKev);
$audit = $lire($fichierAudit);

$actions = [];
$infos = [];

// 1. Registre d'Adobe
$suivies = $statut['vulnerability_status'] ?? [];
foreach ($statut['missing_patches'] ?? [] as $patch) {
    $id = is_array($patch) ? ($patch['id'] ?? $patch['name'] ?? json_encode($patch)) : (string) $patch;
    $actions[] = "Patch Adobe publié et non appliqué : `$id` → le télécharger, l'ajouter à `shop/patches/appliquer.sh`, déployer.";
}
foreach ($suivies as $cve => $v) {
    if (!in_array($v['status'] ?? '', ['PROTECTED', 'NOT_APPLICABLE'], true)) {
        $actions[] = "`$cve` : statut « {$v['status']} » dans le registre d'Adobe.";
    }
}
$infos[] = sprintf(
    'Registre d\'Adobe : base %s, %d patchs appliqués, %d CVE suivies (source %s).',
    $statut['base_version'] ?? '?',
    count($statut['applied_patches'] ?? []),
    count($suivies),
    $statut['registry_source'] ?? '?'
);

// 2. Catalogue KEV
$magento = array_filter(
    $kev['vulnerabilities'] ?? [],
    static fn (array $v): bool => (bool) preg_match('/adobe|magento/i', $v['vendorProject'] ?? '')
        && (bool) preg_match('/commerce|magento/i', $v['product'] ?? '')
);
foreach ($magento as $v) {
    $cve = $v['cveID'];
    if (isset(CORRIGEES_DANS_LA_BASE[$cve])) {
        continue;
    }
    $etat = $suivies[$cve]['status'] ?? null;
    if ($etat === null) {
        $actions[] = "**$cve exploitée** (catalogue CISA du {$v['dateAdded']}, échéance fédérale {$v['dueDate']}) et **inconnue du registre d'Adobe** : chercher le bulletin ou le hotfix, appliquer sous 72 h.";
    } elseif (!in_array($etat, ['PROTECTED', 'NOT_APPLICABLE'], true)) {
        $actions[] = "**$cve exploitée** (catalogue CISA du {$v['dateAdded']}) : statut « $etat » — appliquer sous 72 h.";
    }
}
$infos[] = sprintf(
    'Catalogue CISA %s : %d failles exploitées sur Magento, toutes couvertes sauf mention ci-dessus.',
    $kev['catalogVersion'] ?? '?',
    count($magento)
);

// 3. composer audit
$avis = $audit['advisories'] ?? [];
foreach ($avis as $paquet => $liste) {
    foreach ($liste as $a) {
        $actions[] = sprintf('Avis de sécurité sur `%s` %s : %s (%s).', $paquet, $a['affectedVersions'] ?? '', $a['title'] ?? '?', $a['cve'] ?? $a['advisoryId'] ?? '?');
    }
}
$infos[] = 'Dépendances (composer audit) : ' . ($avis === [] ? 'aucun avis hors exceptions justifiées.' : count($avis) . ' paquet(s) touché(s).');

// 4. Versions 2.4.9-pN
if ($fichierVersions !== null && is_readable($fichierVersions)) {
    $versions = array_filter(preg_split('/[\s,]+/', (string) file_get_contents($fichierVersions)), static fn ($v) => preg_match('/^2\.4\.9-p\d+$/', $v));
    if ($versions !== []) {
        usort($versions, 'version_compare');
        $infos[] = '**Version corrective publiée par Adobe : ' . end($versions) . '** → planifier la mise à jour (les patchs isolés deviennent inutiles).';
    }
}

echo "## Veille sécurité du " . gmdate('d/m/Y') . "\n\n";
if ($actions === []) {
    echo "Aucune action requise.\n\n";
} else {
    echo "### Action requise\n\n";
    foreach ($actions as $a) {
        echo "- [ ] $a\n";
    }
    echo "\nDélais : faille exploitée 72 h ; correctif de sécurité critique 7 jours ; autres au déploiement mensuel.\n\n";
}
echo "### Sources\n\n";
foreach ($infos as $i) {
    echo "- $i\n";
}

exit($actions === [] ? 0 : 1);
