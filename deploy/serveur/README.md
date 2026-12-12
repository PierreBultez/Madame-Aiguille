# Provisionnement et déploiement sur le VPS

VPS OVH, Ubuntu 26.04 LTS, partagé avec d'autres sites de Pierre. `<vps>` désigne l'accès SSH du serveur (hôte, port et
utilisateur restent hors du dépôt, qui est public). Chaque script est idempotent, lisible avant exécution, sans aucun
secret, et se lance depuis le poste de Pierre.

Scripts autonomes (10 à 65) :

```bash
ssh <vps> 'bash -s' < deploy/serveur/<script>.sh
```

Scripts qui ont besoin des gabarits et de `deploy/bascule.sh` (70, 74, 80, 90, 96 et 99) : le dossier `deploy/` est envoyé dans un
répertoire temporaire du serveur, puis supprimé.

```bash
tar -C deploy -cz . | ssh <vps> 'D=$(mktemp -d) && tar -C "$D" -xz && bash "$D/serveur/70-hebergement.sh"; rm -rf "$D"'
```

| Script | Rôle | État |
|---|---|---|
| `10-depots.sh` | Dépôts APT MariaDB 12.3, OpenSearch 3.x, RabbitMQ (deb822) | appliqué le 10/10/2026 |
| `20-mariadb.sh` | Sauvegarde complète puis MariaDB 12.3 et `mariadb-upgrade` | appliqué le 10/10/2026 |
| `30-php.sh` | PHP 8.5 natif et ses extensions, réglages repris de 8.4 | appliqué le 10/10/2026 |
| `40-opensearch.sh` | OpenSearch 3, nœud unique local, tas 2 Go | appliqué le 09/10/2026 |
| `50-varnish.sh` | Varnish 7 local devant Magento, 1 Go | appliqué le 09/10/2026 |
| `60-valkey.sh` | Valkey à la place de Redis (sites Laravel, 6379) + cache (6380) et sessions (6381) Magento | appliqué le 10/10/2026 |
| `65-rabbitmq-guest.sh` | Supprime le compte RabbitMQ `guest` ; s'arrête si une connexion l'utilise encore | appliqué le 02/11/2026 (seul reste le compte `madame-aiguille`) |
| `95-ouverture-ventes.sh` | Ouverture des ventes : retire l'en-tête `X-Robots-Tag` de nginx (copie, test, retour arrière), puis contrôle en-tête, balise robots, `robots.txt` et sitemap | à jouer après le déploiement du patch `OpenStoreToSearchEngines` |
| `96-guide-magento.sh` | Site de documentation `guide-magento.pierrebultez.com` : dossier `/var/www/guide-magento`, nginx statique (`nginx/guide-magento.conf`), certificat Let's Encrypt ; vérifie d'abord le DNS. Contenu publié par `docs-site/publier.sh` | à jouer une fois, après l'enregistrement DNS |
| `97-taille-envois.sh` | Ajoute `client_max_body_size 64m` au bloc backend nginx (8080) : sans lui, 413 au-delà de 1 Mo derrière Varnish (photo de contact) | appliqué le 02/11/2026 |
| `98-cache-guide.sh` | Ajoute `Cache-Control: no-cache` aux pages du site guide-magento : sans lui, le navigateur gardait les anciennes pages après une publication | appliqué le 02/11/2026 |
| `99-matomo.sh` | Mesure d'audience **Matomo** sur `stats.madame-aiguille.fr` (lot 9) : vérifie le DNS et les extensions PHP, paquet officiel à **signature GPG vérifiée** (empreinte publiée par Matomo), utilisateur système `matomo`, `/var/www/matomo`, base et utilisateur MariaDB `matomo` (mot de passe généré dans `~/matomo-mariadb.txt`, 0600, jamais affiché), pool PHP-FPM (`php-fpm/matomo.conf`), nginx durci (`nginx/matomo.conf` : seuls `index.php`, `matomo.php`, `piwik.php` exécutés), certificat Let's Encrypt, cron `core:archive` horaire, rotation des journaux `/var/log/matomo/`. Rejouable : copie `*.avant-99-<date>` de ce qu'il remplace, retour arrière si `nginx -t` ou `php-fpm -t` échoue. Ne met pas Matomo à jour | appliqué le 03/11/2026 (Matomo 5.14.2), rejoué pour refuser `/console` et `/tests/` |
| `70-hebergement.sh` | Utilisateur `madame-aiguille`, arborescence, pool PHP-FPM, réglages MariaDB, certificat `madame-aiguille.fr` + `www`, rotation des journaux | à jouer |
| `80-installer-magento.sh <version>` | Installation neuve dans une version envoyée par GitHub Actions, réglages du serveur, VCL, cron, mise en ligne, activation nginx | appliqué le 10/10/2026 |
| `90-acces-admin.sh <ip> [<ip>…]` | Administration : IP autorisées ou mot de passe HTTP (`satisfy any`) ; rejouable pour changer la liste | à jouer, après le mot de passe |
| `71-conservation-journaux.sh` | Journaux nginx 90 jours, Magento 13 semaines (preuves pour un incident) | appliqué le 12/12/2026 |
| `72-rotation-secrets.sh` | Nouveaux mots de passe MariaDB et RabbitMQ de la boutique, `env.php` réécrit, connexions vérifiées, sessions et caches vidés ; aucun secret affiché. Maintenance active et cron arrêté exigés | appliqué le 12/12/2026 (incident) |
| `74-durcissement-nginx.sh` | Réinstalle `nginx/madame-aiguille.conf` : limitation de débit de `/rest` et `/graphql` (5/s par IP, pointes de 30, sinon 429), aucun script servi sous `/media/` ou `/static/`. Copie, `nginx -t`, retour arrière, contrôles (accueil, 404, rafale) | à jouer |
| `75-rabbitmq-local.sh` | RabbitMQ n'écoute plus qu'en local : AMQP 127.0.0.1:5672, interface web 15672 désactivée, distribution Erlang (25672) et epmd (4369) sur la boucle locale. Coupure de quelques secondes ; retour arrière automatique si la boutique ne se connecte plus | à jouer |
| `76-detection-quotidienne.sh` | Détection quotidienne d'une compromission à 06:40 (scripts dans `media`/`var`, code modifié après la bascule, injection dans les journaux, comptes administrateurs, intégrations, `<script>` dans les contenus, crontab et processus du pool) ; email d'alerte, et « rien à signaler » chaque lundi. Identifiants SMTP : commande ci-dessous | à jouer, après les identifiants |

### Accès à l'administration

Le formulaire de connexion de Magento, sur un domaine neuf, a été signalé à tort comme hameçonnage par Chrome
(10/10/2026). Depuis, il n'est servi qu'aux IP autorisées ; ailleurs, nginx demande d'abord un identifiant et un mot de
passe HTTP communs à Pierre et Céline (hors dépôt), puis Magento demande son propre compte et la double
authentification. Le mot de passe HTTP se crée ou se change ainsi (saisie masquée, seul le hachage est stocké) :

```bash
ssh -t <vps> 'read -rp "Identifiant HTTP : " U; read -rsp "Mot de passe HTTP : " P; echo; read -rsp "Confirmation : " C; echo; [ -n "$U" ] && [ -n "$P" ] && [ "$P" = "$C" ] || { echo "Identifiant vide ou mots de passe différents"; exit 1; }; printf "%s:%s\n" "$U" "$(printf %s "$P" | openssl passwd -6 -stdin)" | sudo tee /etc/nginx/madame-aiguille-admin.htpasswd >/dev/null && sudo chown root:www-data /etc/nginx/madame-aiguille-admin.htpasswd && sudo chmod 0640 /etc/nginx/madame-aiguille-admin.htpasswd && echo "Mot de passe enregistré"; unset U P C'
```

Puis la liste d'IP (celle de la box de Pierre aujourd'hui ; ajouter celle de Céline quand elle sera connue) :

```bash
tar -C deploy -cz . | ssh <vps> 'D=$(mktemp -d) && tar -C "$D" -xz && bash "$D/serveur/90-acces-admin.sh" <ip> [<ip>…]; rm -rf "$D"'
```

Matomo (`/var/www/matomo`) tourne sous son propre utilisateur `matomo`, sans accès à la boutique ; sa base MariaDB
`matomo` est distincte de celle de Magento. Commandes : `sudo -u matomo php8.5 /var/www/matomo/console …`.

Ports locaux : MariaDB 3306, OpenSearch 9200, Valkey 6379 / 6380 / 6381, Varnish 6081 (admin 6082), nginx backend 8080,
RabbitMQ 5672. Aucun n'est ouvert par le pare-feu, qui n'autorise que SSH, 80, 443 et les services des autres sites.

### Identifiants d'envoi de la détection quotidienne (76)

Une **clé SMTP Brevo dédiée** (Brevo › SMTP & API › SMTP › « Générer une nouvelle clé SMTP », nommée
« Détection serveur »), distincte de celle de la boutique : on peut la révoquer seule. Fichier root en 600, hors dépôt,
saisi sans écho :

```bash
ssh -t <vps> 'sudo install -d -m 700 /root/.config && read -rp "Identifiant SMTP Brevo : " U && read -rsp "Clé SMTP : " P && echo && read -rp "Email destinataire : " D && printf "SMTP_USER=%q\nSMTP_PASS=%q\nDESTINATAIRE=%q\n" "$U" "$P" "$D" | sudo tee /root/.config/madame-aiguille-detection >/dev/null && sudo chmod 600 /root/.config/madame-aiguille-detection && echo enregistré'
```

## Arborescence de la boutique

```
/var/www/madame-aiguille/
├── releases/<AAAAMMJJ-HHMMSS>-<commit>/   versions construites par GitHub Actions (cinq conservées)
├── shared/app/etc/env.php                 secrets du serveur, 0600, utilisateur madame-aiguille
├── shared/var/                            journaux, caches fichiers, privé
├── shared/pub/media/                      médias
├── shared/sauvegardes/                    dumps pris avant chaque setup:upgrade
└── current -> releases/…                  version en ligne (nginx, cron)
```

Le code appartient à Pierre et n'est que lisible par le groupe `madame-aiguille` : PHP-FPM, le cron et les commandes
Magento tournent sous cet utilisateur système sans connexion (`sudo -u madame-aiguille php …/bin/magento`).

## Déployer, revenir en arrière

- **Déployer** : GitHub › Actions › *Déploiement* › *Run workflow*, case « Publier la version sur le serveur » cochée.
- **Revenir à une version précédente** : `ssh <vps> 'bash -s -- <version>' < deploy/bascule.sh`. Si la version
  récente avait lancé `setup:upgrade`, restaurer aussi `shared/sauvegardes/avant-<version>.sql.gz`.
- En cas d'échec pendant `setup:upgrade`, le site reste en maintenance sur l'ancienne version : corriger, puis
  relancer la bascule ou `maintenance:disable`.

Les sauvegardes faites par les scripts 20 et 70 à 80 restent sur le serveur (`/home/pierre/sauvegardes/`,
`shared/sauvegardes/`) : elles contiennent des données personnelles.
