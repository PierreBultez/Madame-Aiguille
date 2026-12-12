# Documentation du thème Madame Aiguille

Document interne — v3.5 (06/11/2026), **tous les lots livrés** — le lot 8, dernier lot, est clos le 02/11/2026, puis le lot 9 (mesure d'audience, §30) et le lot 10 (assistant IA des fiches produits, §31) ; boutique entièrement en français (§28), **en ligne et ouverte aux moteurs de recherche sur `https://madame-aiguille.fr`** depuis le 02/11/2026 (§29 « Ouverture des ventes »), paiement Stripe en live (§26). La vie de la boutique après le développement — surveillance, renouvellements, sauvegardes, mises à jour, retour arrière — est dans `docs/guide-exploitation.md` ; ce qui reste ouvert, au §23.

Les tableaux « où modifier quoi » distinguent ce qui se règle **dans l'admin** (Céline, sans code) de ce qui se change **dans le code** (Pierre).

Ce document décrit ce qui a été construit, où se trouve chaque chose, et **où modifier quoi** — dans le code ou dans le back-office Magento. **Céline peut aller directement au §24**, qui récapitule tout ce qui se règle sans toucher au code. **Tout développement se termine par le §25**, le rituel de fin de lot. Il complète `guide-bonnes-pratiques-hyva.md` (conventions de code) et `charte-graphique.md` / l'artboard *Design System* (décisions visuelles).

## 1. Vue d'ensemble

| Élément | Emplacement | Rôle |
|---|---|---|
| Thème enfant | `shop/app/design/frontend/MadameAiguille/default/` | Tout le visuel : CSS, templates, layouts, fontes, images |
| Module | `shop/app/code/MadameAiguille/Theme/` | Tout le PHP : ViewModels, routes, configuration admin, data patches |
| Module du tunnel | `shop/app/code/MadameAiguille/Checkout/` | Lot 5 : point relais, retrait sur rendez-vous, paiement sur place, emballage cadeau, et leurs composants Knockout (§26) |
| Documentation | `docs/` | Cahier des charges, spécifications, charte, maquettes, ce document |

Parent : `Hyva/default` 1.5.2 (`vendor/hyva-themes/magento2-default-theme`). **On ne modifie jamais `vendor/`.** Un template du parent se surcharge en le copiant au même chemin relatif dans le thème enfant (`Magento_Theme/templates/html/header.phtml`, par exemple).

**Règle d'architecture visuelle** : toute surcharge de rendu frontend vit dans le thème enfant, même lorsqu'un module dédié porte la logique métier. Le module expose ses blocs, ViewModels, contrôleurs, validations et configurations ; le thème enfant surcharge ses layouts, `.phtml`, CSS, assets et templates JavaScript. Exemple : le traitement sécurisé de Contact reste dans `app/code/MadameAiguille/Contact`, mais son formulaire est rendu par `app/design/frontend/MadameAiguille/default/MadameAiguille_Contact/templates/form.phtml`. Le checkout Luma applique cette règle dans `MadameAiguille/checkout` (§27). Les composants fonctionnels du lot 5 restent fournis par `MadameAiguille_Checkout` ; leurs gabarits habillés sont surchargés dans ce thème Luma enfant, sans modifier leurs validations ni leurs calculs (§26).

Le thème est activé pour la vue *Default Store View* (`design/theme/theme_id = 5`, admin *Contenu › Design › Configuration*).

### Arborescence du thème

```
MadameAiguille/default/
├── theme.xml, registration.php, composer.json
├── etc/view.xml                         tailles d'images catalogue (ratio 4:5), options de galerie
├── i18n/fr_FR.csv                       traductions des libellés Hyvä rencontrés
├── Hyva_Theme/web/svg/lucide/          icônes ajoutées au jeu Lucide (pinterest.svg)
├── MadameAiguille_Theme/
│   ├── layout/madameaiguille_styleguide_index_index.xml
│   └── templates/styleguide.phtml       page de contrôle /styleguide
├── MadameAiguille_Contact/
│   ├── layout/contact_index_index.xml   composition visuelle de la page Contact
│   └── templates/form.phtml             surcharge du formulaire du module Contact
├── Magento_Catalog/
│   ├── layout/catalog_category_view.xml page catégorie (1 colonne, en-tête, tri, état vide)
│   ├── layout/catalog_list_item.xml     carte produit : ViewModel, sans liste d'envies
│   ├── layout/catalog_product_view.xml  fiche produit (blocs retirés, ViewModels, rassurance)
│   └── templates/
│       ├── category/header.phtml        titre orné + description de catégorie
│       ├── product/list.phtml           grille, séries terminées, pagination
│       ├── product/list/item.phtml      carte produit
│       ├── product/list/empty.phtml     états vides (catégorie, recherche)
│       ├── product/list/toolbar*.phtml  compteur + tri
│       ├── product/product-detail-page.phtml
│       ├── product/view/product-info.phtml   colonne d'achat
│       ├── product/view/{quantity,addtocart,gallery,details,breadcrumbs}.phtml
│       └── product/slider/product-slider.phtml  « Vous aimerez aussi »
├── Magento_CatalogSearch/
│   ├── layout/catalogsearch_result_index.xml
│   └── templates/result.phtml           page de résultats (en-tête, liste ou état vide)
├── Magento_LayeredNavigation/layout/    handles *_type_layered forcés en 1 colonne
├── Magento_Swatches/templates/product/  sélecteur de taille (renderer + swatch-item)
├── Magento_Theme/
│   ├── layout/default.xml               header, logo, footer (fusionné avec le parent)
│   ├── layout/default_head_blocks.xml   preload des fontes, bloc des icônes
│   ├── web/favicon.ico                  favicon 16 à 64 px : l'aiguille et le fil (docs/logos/03-aiguille-et-fil.ico)
│   └── templates/html/
│       ├── head/icons.phtml             icône SVG et icône d'écran d'accueil iOS
│       ├── header.phtml                 header (bandeau, grille, panier)
│       ├── header/logo.phtml            logo responsive
│       ├── header/menu/desktop.phtml    navigation ≥ md
│       ├── header/menu/mobile.phtml     burger + tiroir < md
│       ├── breadcrumbs.phtml            fil d'Ariane (catégories, CMS)
│       ├── pager.phtml                  pagination 44 px
│       ├── footer.phtml                 pied de page
│       └── footer/{brand,shop,links,services,column,copyright}.phtml
└── web/
    ├── css/styles.css                   GÉNÉRÉ — jamais édité, jamais commité
    ├── fonts/                           .woff2 + licences FFL
    ├── images/logo-madame-aiguille.svg  logo officiel du header, du footer et du tunnel (vectoriel)
    ├── images/logo-madame-aiguille-email.png  le même en PNG 440 px pour les emails
    ├── images/favicon.svg, apple-touch-icon.png  icônes carrées (l'aiguille et le fil)
    └── tailwind/
        ├── tailwind-source.css          point d'entrée : @source, @theme (tokens)
        ├── hyva.config.json             tokens de couleur (oklch) + inclusion du parent
        ├── src/fonts.css                @font-face
        ├── base/                        preflight Hyvä + brand.css (règles de base marque)
        ├── components/                  button, badge, card, forms, messages, layout, wrapper…
        ├── theme/                       styles de pages (copiés du parent)
        ├── utilities/                   fallback, icônes, ornaments.css (feston)
        └── generated/                   GÉNÉRÉ par npm run generate — ignoré par git
```

### Arborescence du module

```
MadameAiguille/Theme/
├── registration.php, composer.json
├── etc/module.xml, etc/config.xml (valeurs par défaut), etc/acl.xml
├── etc/adminhtml/system.xml             section admin « Madame Aiguille » (réseaux sociaux, catalogue)
├── etc/frontend/routes.xml              route /styleguide
├── etc/di.xml                           plugins de purge des caches produit
├── etc/crontab.xml                      cron nocturne du badge « Nouveauté »
├── Controller/Index/Index.php           page de contrôle (404 en production)
├── Cron/RefreshNoveltyBadges.php
├── Model/Cache/FlushProductCacheBySkus.php
├── Plugin/Inventory/FlushCacheAfter{Reservations,SourceItemsSave}.php
├── ViewModel/
│   ├── SocialLinks.php                  liens réseaux sociaux (footer)
│   ├── Catalog/Sorting.php              options du sélecteur de tri
│   ├── Product/LimitedSeries.php        TOUTES les règles séries limitées / stock / badges
│   └── Product/Characteristics.php      lignes du tableau Caractéristiques
├── Test/Unit/ViewModel/Product/LimitedSeriesTest.php
└── Setup/Patch/Data/
    ├── CreateStaticPages.php            pages CMS légales
    ├── CreateHeaderAnnouncementBlock.php bloc bandeau
    ├── CreateCatalogAttributes.php      taille, serie_limitee, taille_serie, weight requis
    ├── CreateCreationAttributeSet.php   attribute set « Création »
    ├── CreateProductDetailAttributes.php composition, dimensions, entretien
    ├── CreateProductReassuranceBlock.php bloc CMS product_reassurance
    └── MakeCreatedAtSortable.php        tri « Nouveautés »
```

## 2. Chaîne de build CSS (Tailwind v4)

```bash
cd shop/app/design/frontend/MadameAiguille/default/web/tailwind
npm ci                 # une fois (Node ≥ 20, cf. .nvmrc)
npm run watch          # développement : rebuild à chaque modification
npm run build          # production : minifié
```

`npm run generate` (lancé par les deux) produit `generated/hyva-source.css` (scan des templates du parent et des modules Hyvä listés dans `app/etc/hyva-themes.json`) et `generated/hyva-tokens.css` (tokens de `hyva.config.json`).

Après un build, en mode developer, la feuille est servie directement (`pub/static` est un lien symbolique / matérialisation automatique). En production : `bin/magento setup:static-content:deploy fr_FR`.

**Pièges connus**

- Il n'y a **pas** de `tailwind.config.js` : tout est dans `tailwind-source.css` (`@theme`, `@source`) et `hyva.config.json`.
- Tailwind v4 CLI **ne rebase pas** les `url()` des fichiers importés : dans `src/fonts.css`, les chemins sont écrits relatifs au CSS compilé (`../fonts/`).
- Une séquence `*/` dans un commentaire CSS (par ex. `gray-*/slate-*`) ferme le commentaire et casse le build.
- Les classes utilisées **uniquement** dans le CMS (pages, blocs) ne sont pas vues par le scanner : les déclarer dans `@source inline(...)` de `tailwind-source.css`, sinon elles disparaissent du CSS.
- `@utility container` est défini dans `components/wrapper.css` (marges 20 / 80 px) — ne pas le redéfinir ailleurs.
- **La feuille compilée est servie sous une URL versionnée figée** (`/static/version…/css/styles.css`). Après un build, le navigateur peut continuer à servir l'ancienne version : une règle pourtant présente dans `web/css/styles.css` semble alors « ne pas prendre ». Recharger sans cache (Ctrl+Maj+R) ; en cas de doute, comparer la taille du fichier servi et celle du fichier compilé.

## 3. Tokens de design — où changer quoi

### Couleurs

`web/tailwind/hyva.config.json` → `tokens.values.color`, en **oklch** (hex de contrôle dans `notice`). Génère `--color-<nom>` → classes `bg-<nom>`, `text-<nom>`, `border-<nom>`.

| Token | Hex | Usage |
|---|---|---|
| `brand` | #8A615C | boutons principaux, titres, liens, prix |
| `brand-dark` | #6E4D49 | survol ; texte courant sur fond blush (`.on-blush`) |
| `brand-active` | #5F4139 | bouton enfoncé |
| `brand-rose` | #C3867A | **décoratif seulement** — jamais de texte (3,0:1) |
| `brand-nude` | #E9C3AD | filets, bordures, ornements — jamais de texte |
| `brand-blush` | #F4E7E7 | fonds de section, cartes, footer |
| `brand-ivory` | #FAF0EB | fond de page |
| `brand-paper` | #FFFCFA | cartes, header |
| `brand-ink` | #5F4A41 | corps de texte |
| `brand-muted` | #77635A | texte secondaire, placeholders (4,99:1) |
| `brand-line` | #F2E0D7 | filets de cartes |
| `field-border` | #D8C3B8 | bordure des champs |
| `success` / `error` / `info` (+ `-dark`, `-bg`, `-border`) | | alertes, badges, validation |
| `disabled-bg` / `disabled-fg` / `disabled-border` / `disabled-muted` | | état désactivé unique |
| `soldout-bg` / `soldout-fg` / `soldout-border` | | badge « Épuisé » |

Dans `tailwind-source.css` (`@theme`), les tokens Hyvä sont mappés dessus (`primary → brand`, `bg → brand-ivory`, `surface → brand-paper`, `fg → brand-ink`…) et les neutres Tailwind (`gray-*`, `slate-*`, `white`, `black`, `red/green/blue/yellow`) sont **remappés** sur la palette chaude : un template hérité du parent qui utilise `border-gray-300` obtient `field-border`. Changer une couleur = changer une ligne dans `hyva.config.json`.

### Typographie

`tailwind-source.css` → `@theme` :

| Classe | Taille · interlignage | Usage |
|---|---|---|
| `text-caption` | 13 px · 1,5 | mentions, aides de saisie — **plancher** |
| `text-label` | 15 px · 1,3 | labels, boutons S |
| `text-base` | 16 px · 1,6 | corps — **plancher** |
| `text-lead` | 18 px · 1,55 | accroches (avec `italic`) |
| `text-subtitle` / `-lg` | 18 / 20 px | H3, nom en vignette, prix |
| `text-title` / `-lg` | 26 / 32 px | H1 de page, nom en fiche (Sentient Medium) |
| `text-display` | 30 px | **plancher Britney** |
| `text-display-lg` / `-xl` / `-2xl` | 32 / 40 / 64 px | H2, hero |

Familles : `font-display` (Britney — titres uniquement, ≥ 30 px, jamais `italic`) et `font-body` (Sentient, défaut du `body`). Graisses : `font-light` 300, `font-normal` 400, `font-medium` 500, `italic`. Interlettrage des intitulés en capitales : `tracking-label` (0,14 em).

Fontes : `web/fonts/*.woff2` servies telles quelles (licence ITF), déclarées dans `web/tailwind/src/fonts.css`, préchargées dans `Magento_Theme/layout/default_head_blocks.xml`. Ajouter une graisse = un `@font-face` + le fichier, rien d'autre.

### Rayons, ombres, grille

- `rounded-xs` 2 px (badges) · `rounded-sm` 4 px (champs, boutons) · `rounded-md` 6 px (cartes) · `rounded-full`. Tout au-delà est plafonné à 6 px.
- `shadow-soft` / `shadow-card` / `shadow-raised` / `shadow-drawer`, teintées `brand-ink` ; les `shadow-sm…2xl` de Tailwind y sont remappées.
- Conteneur : `container` = marges 20 px (mobile) / 80 px (≥ lg), plafond 1440 px. Points de rupture Tailwind par défaut (`sm` 640, `md` 768, `lg` 1024, `xl` 1280, `2xl` 1440).
- Espacements : échelle Tailwind (4 px). Rythme des sections : 64 px mobile / 96 px desktop (`py-16 md:py-24`).

## 4. Composants CSS

Définis dans `web/tailwind/components/` ; démonstration sur `/styleguide`.

| Classe | Fichier | Notes |
|---|---|---|
| `btn` (= secondaire), `btn-primary`, `btn-link`, `btn-size-sm` (44 px), `btn-size-lg` (56 px) | `button.css` | états survol / actif / désactivé / `aria-busy`. API `--btn-*` du parent conservée |
| `form-input`, `form-select`, `form-textarea`, `form-checkbox`, `form-radio`, `.field`, `.field-error .messages`, `.field-note` | `forms.css` + tokens `--form-*` dans `@theme` | 48 px, erreur via `aria-invalid="true"` |
| `message` + `success` / `error` / `notice` | `messages.css` | alertes Magento (messages système inclus) |
| `card`, `card-interactive` | `card.css` | |
| `badge` + `badge-new` / `badge-limited` / `badge-scarce` / `badge-soldout` | `badge.css` | |
| `scallop scallop-from-<couleur> scallop-to-<couleur>` | `utilities/ornaments.css` | feston entre deux sections |
| `header-grid`, `footer-grid` | `layout.css` | grilles du header / footer |
| `full-bleed` | `layout.css` | bande pleine largeur depuis l'intérieur du conteneur (barre de tri, sections de la fiche) ; `.page-wrapper` rogne le débordement |
| `on-blush` | `base/brand.css` | texte courant sur fond blush |
| `swatch-option[data-swatch-type="text"]` | `swatches.css` | sélecteur de taille en boutons 120 × 56 px : choisi en aplat brand, épuisé grisé et barré |
| `product-gallery`, `gallery-thumb` | `slider.css` | miniatures 4:5 du pager de la galerie |
| `pdp-price`, `pdp-price-compact` | `theme/page-catalog.css` | prix de la fiche (26 / 32 px) et de la barre collante mobile ; `.product-item` règle le prix des cartes |
| `franco-bar` (+ `-message`, `-track`, `-fill`, `-amounts`, `franco-bar-reached`) | `theme/page-cart.css` | barre de livraison offerte, page panier et mini-panier ; l'état `reached` passe en vert |
| `cart-lines`, `cart-line*`, `qty-stepper` | `theme/page-cart.css` | tableau du panier ≥ 768 px, cartes empilées en dessous, sélecteur de quantité |
| `cart-summary-panel`, `cart-total-row`, `cart-summary-block` | `theme/page-cart.css` | récapitulatif, totaux et blocs repliables (code promo, estimation) |
| `cart-drawer*` | `theme/page-cart.css` | mini-panier en tiroir ; `.cart-drawer[open]` force la colonne et anime le glissement |

Les composants du catalogue (carte produit, pagination, sélecteurs de quantité et de taille, états vides) sont écrits en classes utilitaires directement dans leurs templates ; leur référence visuelle est sur `/styleguide`, sections « Lot 2 · catalogue ».

Règles de base (`base/brand.css`) : liens sans classe soulignés nude, `font-display` jamais italique, anneau de focus ivoire sur fond `bg-brand`, chiffres tabulaires sur `.price`.

### Gabarit partagé de titre de section — lot 3, étape 2

Template : `MadameAiguille_Theme/templates/section/heading.phtml` dans le thème enfant. Il est utilisé par `Magento_Catalog/templates/category/header.phtml`, `Magento_Catalog/templates/product/slider/product-slider.phtml` et les trois exemples réels du styleguide (`/styleguide#sg-section-heading`). Les prochains blocs d'accueil réutiliseront ce même rendu.

| Quoi | Où | Comment |
|---|---|---|
| Titre et description de catégorie | Admin › *Catalogue › Catégories › Contenu* | Le nom reste le H1 Sentient 26 / 32 px. La description HTML CMS conserve son rendu natif sous le titre |
| Titre du slider produit | Layout / données du bloc slider (`title`, `heading_tag`, `heading_css_classes`) | Les paramètres existants sont conservés ; ajout des options `subtitle`, `link_label`, `link_url` |
| Ornements et disposition communs | `MadameAiguille_Theme/templates/section/heading.phtml` | Filets décoratifs de 48 px sous 640 px, 96 px au-delà ; transparents sur papier, ivoire et blush |
| Typographie de section | même template, valeur par défaut de `heading_class` | Britney 30 px, 40 px dès 768 px ; accroche Sentient italique 18 px, texte et lien `brand-dark` compatibles avec le fond blush |
| Lien facultatif | données du bloc appelant | Sous l'accroche, cible d'au moins 44 px de haut, focus natif du thème conservé ; masqué si URL ou libellé absent |

**API de présentation** : le bloc appelant fournit un tableau `section_heading` (`title`, `tag`, `id`, `heading_class`, `subtitle`, `link_label`, `link_url`), puis appelle `fetchView($block->getTemplateFile('MadameAiguille_Theme::section/heading.phtml'))`, comme pour les colonnes du footer. Il est aussi possible de déclarer directement ce template avec le tableau en arguments de layout. Le niveau de titre est limité à `h1`…`h6`, avec `h2` par défaut. Tous les textes et attributs sont échappés ; `title`, `subtitle` et `link_label` attendent du texte brut traduit par l'appelant. Aucun HTML CMS brut ne transite par ce gabarit ; il reste rendu par le bloc CMS ou le renderer natif de catégorie. Le composant ne porte aucune règle catalogue/stock.

Le scanner Tailwind couvre déjà tous les `.phtml` du thème : ces classes sont compilées automatiquement. Après changement : `npm run build`, puis `bin/magento cache:clean full_page block_html`. En développement, si le navigateur conserve l'ancienne feuille CSS malgré le rebuild, effectuer un rechargement sans cache (Ctrl+Maj+R).

**Recette technique** : syntaxe PHP des quatre templates et build Tailwind validés ; captures Chrome headless à 390 et 1440 px sur le styleguide, la catégorie Trousses de toilette et la fiche Sac Aurora Verveine. Contrôle des titres longs, du fond blush et des ornements mobiles. Recette Pierre de cette étape en attente.

## 5. Header

Template : `Magento_Theme/templates/html/header.phtml`. Layout : `Magento_Theme/layout/default.xml` (bloc `header-content`).

| Quoi | Où | Comment |
|---|---|---|
| **Bandeau d'annonce** | Admin › *Contenu › Blocs › `header_announcement`* | Modifier le texte ; vider ou désactiver le bloc pour masquer le bandeau. Vider le cache `full_page` ensuite (`bin/magento cache:clean full_page`) |
| **Logo** | `web/images/logo-madame-aiguille.svg`, tiré de `docs/logos/madame-aiguille-vectoriel.svg` (version définitive du 02/11/2026, coordonnées arrondies au dixième : 52 Ko, 21 Ko compressé) ; le thème du tunnel en a sa copie. Les emails utilisent `web/images/logo-madame-aiguille-email.png` (440 × 81, tiré de `docs/logos/madame-aiguille-transparent.png`), Gmail n'affichant pas le SVG ; ou admin › *Contenu › Design › Configuration › Header › Logo* (prioritaire s'il est renseigné) | Tailles : 240 px mobile · 288 px md · 356 px lg (classes `w-60 md:w-72 lg:w-89` dans `header/logo.phtml`). Ratio intrinsèque 1864 × 345 et dimensions HTML 356 × 66. Texte alternatif : config `design/header/logo_alt` |
| **Favicon et icônes** | L'aiguille et le fil, version définitive du 02/11/2026 (`docs/logos/03-aiguille-et-fil.svg`, `.png`, `.ico`) : `Magento_Theme/web/favicon.ico` (16, 32, 48, 64 px ; copie dans le thème du tunnel), `web/images/favicon.svg` et `web/images/apple-touch-icon.png` (180 px sur fond ivoire), déclarés par `Magento_Theme/templates/html/head/icons.phtml` — pas en `<link src>` dans `default_head_blocks.xml`, où Magento rangeait le SVG avec les préchargements de fontes | Toute icône carrée (réseaux sociaux, Stripe…) part de `03-aiguille-et-fil`. Un favicon chargé dans *Contenu › Design › Configuration › HTML Head › Favicon Icon* est prioritaire sur celui du thème |
| **Navigation** | Admin › *Catalogue › Catégories* | Catégories actives et « Inclure dans le menu » sous *Default Category*, 2 niveaux affichés (`getNavigation(3)` — niveau absolu). Aucun lien en dur : le logo est le lien vers l'accueil, À propos / Contact sont dans le footer |
| Compare | `default.xml` → `show_compare` | désactivé |
| Recherche | `header/search-form.phtml` du parent (desktop) ; formulaire simple dans `header/menu/mobile.phtml` (mobile) | raccourci ⌘/Ctrl+K |
| Menu compte | `Magento_Customer::header/customer-menu.phtml` du parent | liens ajoutables via `Magento_Customer/layout/default.xml` (`SortableItems`) |
| Mini-panier | `Magento_Theme::html/cart/cart-drawer.phtml` du parent — à restyler au lot 4 | affiché si `checkout/sidebar/display` = oui |

Points de rupture : burger < 768 px, navigation horizontale ≥ 768 px sur une seconde ligne sous le logo.

## 6. Footer

Template : `Magento_Theme/templates/html/footer.phtml` ; colonnes déclarées dans `Magento_Theme/layout/default.xml` (bloc `footer-content`).

| Quoi | Où | Comment |
|---|---|---|
| Accroche sous le logo | `default.xml` → bloc `footer.brand`, argument `tagline` | texte traduisible |
| **Réseaux sociaux** | Admin › *Stores › Configuration › Général › Madame Aiguille › Réseaux sociaux* | Instagram, Facebook, TikTok (Pinterest retiré au lot 5) — vide = masqué. Ajouter un réseau : `ViewModel/SocialLinks.php` (constante `NETWORKS`) + `system.xml` + icône Lucide (ou SVG dans `Hyva_Theme/web/svg/lucide/`, comme `tiktok.svg`). **Instagram et Facebook affichent leurs logos officiels** (`web/images/footer/instagram.webp`, `facebook.webp`, 48 px pour un affichage à 24, tirés de `docs/logos/`, 02/11/2026) : tableau `$networkLogos` de `footer/brand.phtml` ; un réseau absent du tableau garde son icône Lucide |
| Colonne **Boutique** | automatique : catégories de niveau 1 | `footer/shop.phtml` |
| Colonne **Informations** | `default.xml` → bloc `footer.info`, argument `links` (`label` + `path`) | les `path` sont des URL relatives : identifiant de page CMS, `contact`, etc. |
| Colonne **Paiement & livraison** | `default.xml` → bloc `footer.services`, arguments `payment_methods` / `shipping_methods` ; chaque entrée : `label` (texte alternatif), `image`, `width` / `height` affichés, `text` pour garder le libellé à côté de l'image ; sans `image`, le libellé seul | **Logos officiels depuis le 02/11/2026** (décision de Pierre, à la place des mots du Design System §6.11) : CB, Visa, Mastercard, Apple Pay, Google Pay, Bancontact, Klarna, puis « Sur place au retrait » en texte · Mondial Relay (SVG officiel), « Retrait à l'atelier » avec l'aiguille et le fil. Fichiers dans `web/images/footer/` (WebP 48 px de haut, tirés de `docs/logos/`). Changer de moyen de paiement dans Stripe impose de mettre cette liste à jour |
| **Copyright** | Admin › *Contenu › Design › Configuration › Footer › Copyright* (`design/footer/copyright`) | porte la mention « TVA non applicable, art. 293 B du CGI. » depuis le lot 5 |
| Gabarit de colonne (titre + liste, accordéon mobile) | `footer/column.phtml` | réutilisable via `fetchView` |

## 7. Pages et blocs CMS

Créés par data patch (`Setup/Patch/Data/`), **une seule fois** ; ensuite ils vivent en base et s'éditent dans l'admin (*Contenu › Pages / Blocs*). Rejouer `setup:upgrade` ne les écrase jamais.

| Identifiant | Type | Rôle |
|---|---|---|
| `a-propos` | page | L'histoire de Madame Aiguille |
| `livraison-retours` | page | Livraison et retours — **contenu générique en place** (voir ci-dessous) |
| `cgv` | page | Conditions générales de vente — **contenu générique en place** |
| `mentions-legales` | page | Mentions légales — **contenu générique en place** |
| `confidentialite` | page | Politique de confidentialité — **contenu générique en place** |
| `nos-tissus` | page | galerie de motifs référencés pour préparer une demande par contact |
| `header_announcement` | bloc | bandeau du header |
| `product_reassurance` | bloc | quatre arguments sous le bouton d'achat de la fiche produit : expédition sous 4 à 5 jours ouvrés, paiement, Mondial Relay offert dès 60 €, emballage cadeau (alignés au lot 5) |

### Pages juridiques — contenus génériques

`Setup/Patch/Data/FillLegalPages` remplit les quatre pages juridiques (CGV, mentions légales, livraison et retours, confidentialité) à partir des décisions du call Céline : identité de l'entreprise, franchise de TVA, zone France / Belgique / Luxembourg, point relais Mondial Relay, franco à 60 €, expédition sous 4-5 jours, retrait sur rendez-vous payé sur place, rétractation de 14 jours.

**Ce sont des brouillons, pas des documents validés.** Chaque page s'ouvre sur un bandeau `.cms-draft` qui le dit, et les valeurs encore inconnues sont laissées **entre crochets** : adresse e-mail de contact, coordonnées de l'hébergeur, médiateur de la consommation, prestataire d'envoi d'e-mails, date de mise en ligne. Un `grep` sur `[` dans ces pages liste ce qui reste à combler.

Le patch suit le même principe que celui du lot 3 pour *À propos* : **il ne remplace que le placeholder exact** posé par `CreateStaticPages`. Dès que Céline a touché une page, le patch ne la regarde plus — y compris si on le rejoue. Pour reproposer un contenu générique après coup, il faut passer par l'admin, pas par un nouveau patch.

Côté styles, `theme/page-cms.css` couvre désormais les listes (`ul`, `ol`), les listes de définitions (`dl`/`dt`/`dd`, en deux colonnes au-delà de 640 px) et le bandeau `.cms-draft` — ces balises sont partout dans un texte juridique et n'étaient pas stylées avant.

### Accueil — lot 3, étape 3

L'accueil suit cet ordre : hero, Nouveautés, Incontournables, nouvelles de l'atelier, histoire, arguments, galerie Instagram, newsletter. Les blocs créés par `CreateHomeBlocks` ne sont jamais réécrits après leur première installation : Céline conserve donc toutes ses modifications.

| Zone | Modification dans l'admin | Structure dans le code |
|---|---|---|
| Hero | *Contenu › Blocs* › `home_hero` : titre, texte, image et lien de catégorie | `Magento_Theme/layout/cms_index_index.xml`, styles `.home-hero` : centré et plafonné à 1440 px (`--breakpoint-2xl`), image plafonnée à 240 px sur mobile ; photo réelle depuis le 23/11/2026 : `web/images/home/trousse-velours-ecru.webp` (trousse en velours côtelé écru, `UseCelinePhotos`) |
| Nouveautés | Dates *Définir le produit comme nouveau à partir de / jusqu'au* sur la fiche ; titre et accroche dans `home_new` | widget Magento `NewWidget`, règles de dates natives ; produits épuisés exclus par `ViewModel/Home/Products.php` ; trois lignes au plus : 12 cartes sur 4 colonnes, 6 en mobile sur 2 colonnes (`products_count` dans `cms_index_index.xml`, cartes au-delà de la 6ᵉ masquées sous `md` dans `page-home.css`, 23/11/2026) |
| Incontournables | Fiche produit, groupe *Accueil* › *Incontournable sur l'accueil* ; titre et accroche dans `home_featured` | attribut EAV `home_featured`, quatre produits disponibles au maximum, ordre de création décroissant |
| Marchés, congés, annonces | bloc `home_actualities` pour le titre et l'introduction ; **rendez-vous** dans *Configuration › Madame Aiguille › Nouvelles de l'atelier (accueil)* (lot 11) | bloc CMS indépendant, puis les rendez-vous à venir (`Theme/Model/Home/Events.php`, §32) ; le texte initial est volontairement générique et ne contient ni date ni promesse non validée |
| Histoire | bloc `home_story` | visuel initial `web/images/home/atelier.webp`, remplacé le 23/11/2026 par le portrait de Céline `web/images/home/celine.webp`, aussi en tête de `a-propos` (`UseCelinePhotos` : seule la balise `<img>` d'origine exacte est remplacée ; portrait entier sur « À propos » par `.cms-a-propos .cms-media` dans `page-cms.css`) ; lien vers `a-propos` |
| Arguments | titre du bloc `home_why`, puis ses quatre éléments | grille 2 colonnes mobile / 4 desktop |
| Instagram | bloc `home_instagram` pour les quatre visuels ; URL dans *Stores › Configuration › Général › Madame Aiguille › Réseaux sociaux* | images initiales `web/images/home/ig-1.webp` à `ig-4.webp` ; bouton absent si l'URL Instagram est vide ; il s'ouvre dans un nouvel onglet depuis le lot 11 |
| Newsletter | bloc `home_newsletter` pour l'accroche | formulaire natif Magento retemplété dans `Magento_Newsletter/templates/subscribe.phtml`, reCAPTCHA natif conservé, confirmation par email activée dans `etc/config.xml` |

Le titre affiché des sections structurées est le **titre du bloc CMS**. Désactiver un bloc le masque. Une sélection Nouveautés ou Incontournables sans produit disponible est masquée avec son titre. Les images sont éditables dans le contenu CMS avec le sélecteur de médias ; les fichiers du thème servent de valeurs initiales.

Les cartes utilisent le renderer partagé `product_list_item`. Le tag `madameaiguille_home_products` invalide l'accueil après une sauvegarde produit, une variation de stock MSI ou le cron des dates de nouveauté, y compris lorsque la sélection était auparavant vide.

Pour les données de recette uniquement, `php docs/jeux-de-donnees/accueil.php` coche quatre SKU existants comme Incontournables. Ce script ne crée et ne supprime aucun produit.

Classes Tailwind utilisables dans le CMS : celles listées dans `@source inline(...)` de `tailwind-source.css` (couleurs `bg-/text-/border-brand*`, échelle `text-*`, espacements courants, grilles, `btn`, `badge`, `scallop`, `card`, `prose`, et celles du bloc de rassurance). Pour en ajouter une : la déclarer là, puis `npm run build`.

### Gabarit des pages CMS — lot 3, étape 4

Toutes les pages CMS hors accueil utilisent le gabarit `Magento_Cms/layout/cms_page_view.xml` : titre H1 orné, contenu centré, largeur de lecture d'environ 65 caractères et footer repoussé en bas de l'écran. Le contenu reste celui du moteur CMS natif, avec son filtrage des directives `{{view}}` et `{{store}}` et ses tags de cache.

| Quoi | Modification dans l'admin | Structure dans le code |
|---|---|---|
| Titre visible et balise title | *Contenu › Pages* › page concernée › *Content Heading* et *Page Title* | `ViewModel/Cms/Page.php`, `templates/cms/page.phtml`, titre partagé `section/heading.phtml` |
| Texte, listes, tableaux et liens | éditeur de la page | `.cms-content` dans `web/tailwind/theme/page-cms.css` ; prose limitée à 65 caractères |
| Image large | ajouter un élément avec la classe `cms-media` | image à 260 px mobile / 420 px desktop, rognage `cover` |
| Introduction | paragraphe de classe `cms-lead` | texte 18 px italique Sentient |
| Groupe de boutons | conteneur `cms-actions`, liens `btn btn-primary` ou `btn btn-secondary` | empilé sur mobile, horizontal à partir de `sm` |
| Encart | conteneur `cms-callout` | fond blush et texte `brand-dark` |
| Galerie de tissus | page `nos-tissus`, cartes `fabric-card` dans `fabric-grid` | deux colonnes à toutes les largeurs, images carrées et référence sous le visuel |

Le patch `CreateFabricPageAndPrepareAbout` crée `nos-tissus` une seule fois. Il remplace le placeholder d'À propos uniquement si son contenu correspond encore exactement au texte initial « À rédiger » ; toute modification faite par Céline est préservée. Le texte livré reste générique et signale que l'histoire définitive attend validation. Les contenus Livraison, CGV, Mentions légales et Confidentialité restent « À rédiger » jusqu'à réception des informations réelles.

Pour actualiser la galerie : *Contenu › Pages › Nos tissus*, remplacer chaque image, son texte alternatif, la référence `T01`… et la disponibilité. Le lien *Nos tissus* est ajouté à la colonne Informations du footer. Les liens vers `/contact` sont actifs et peuvent transmettre le SKU d'un produit avec `?product=<sku>`.

## 8. Catalogue — modèle de données

Tout est créé par data patch du module (`Setup/Patch/Data/`) : rejouer `setup:upgrade` ne crée jamais de doublon.

### Attribute set « Création »

**Toute création se saisit avec l'attribute set « Création »** (Admin › *Catalogue › Produits › Ajouter un produit › choisir « Création »*). Il reprend le set Default et ajoute deux groupes :

| Groupe | Attribut (code) | Type | Rôle à l'affichage |
|---|---|---|---|
| Série limitée | Série limitée (`serie_limitee`) | oui / non | Affiche « Série limitée » sur la vignette et la fiche |
| Série limitée | Nombre de pièces de la série (`taille_serie`) | entier | Complète en « Série limitée — 8 pièces » ; ligne « Série : 8 exemplaires » dans Caractéristiques |
| Série limitée | Taille (`taille`) | liste Petit / Grand, swatch texte | Seul axe de variante ; ne sert qu'aux modèles déclinés en deux tailles (produit configurable) |
| Caractéristiques | Composition, Dimensions, Conseils d'entretien | textes libres | Tableau « Caractéristiques » de la fiche. Une ligne vide n'est pas affichée |
| Product Details | Poids (`weight`) | **obligatoire**, en **kilogrammes** | Frais de port au poids (lot 5) ; affiché en grammes dans Caractéristiques (« 140 g ») |
| Product Details | Définir le produit comme nouveau à partir de / jusqu'au (`news_from_date` / `news_to_date`) | dates | Badge « Nouveauté » pendant la période ; le bloc Nouveautés de l'accueil (lot 3) s'en servira aussi. À la **création** d'un produit, les deux dates sont préremplies : aujourd'hui → un mois plus tard (fuseau du magasin), modifiables ou à vider avant d'enregistrer ; un produit existant n'est jamais modifié (`Theme/Ui/DataProvider/Product/Form/Modifier/DefaultNoveltyDates.php`, sortOrder 5 avant `eav`, 23/11/2026) |

Règles d'usage pour Céline :

- **Photos** : ratio **4:5** (portrait), 2 000 px de haut si possible, fond constant ; la première photo est l'image principale, trois vues minimum (ensemble, détail, situation). Les tailles d'affichage sont fixées dans `etc/view.xml` du thème (vignette 480 × 600, fiche 880 × 1100, miniatures 96 × 120) : une photo hors ratio est **rognée**, pas déformée.
- **Modèle à deux tailles** : créer un produit **configurable** sur l'attribut Taille (assistant « Créer des configurations ») ; chaque taille est un produit simple enfant avec son propre stock et son propre poids. La fiche affiche « À partir de » tant qu'aucune taille n'est choisie, et « 140 g (Petit) · 190 g (Grand) » dans Caractéristiques.
- **Stock** : la quantité saisie est le nombre de pièces restantes. À 0, la création passe « Épuisé » automatiquement (elle reste visible, voir ci-dessous). Ne pas cocher « Gérer le stock : non » : les badges et le plafond de quantité en dépendent.
- **Description courte** : une phrase (accroche en italique sous le nom de la fiche, ligne secondaire de la vignette). **Description** : le texte long, mis en forme.

### Règles d'affichage (ViewModel `LimitedSeries`)

Un seul badge par produit, par priorité : **Épuisé** > **Plus que N exemplaires** > **Nouveauté** > **Série limitée — N pièces**. Ces règles vivent dans `ViewModel/Product/LimitedSeries.php`, jamais dans un template.

| Quoi | Où | Comment |
|---|---|---|
| **Seuil de rareté** (« Plus que N exemplaires ») | Admin › *Stores › Configuration › Général › Madame Aiguille › Catalogue › Seuil de rareté* | Défaut 3 ; 0 désactive le badge. Indépendant de « Série limitée » : c'est un fait de stock |
| **Mention sous le prix** (TVA, frais de port…) | même écran, *Mention sous le prix* | Vide = rien n'est affiché. À renseigner quand le statut fiscal sera connu (lot 5) |
| Produits épuisés **visibles** (décision du 05/09/2026) | valeur par défaut du module (`config.xml` : `cataloginventory/options/show_out_of_stock = 1`) | Regroupés en fin de liste sous « Séries terminées », fiche consultable et indexable |
| Poids en kilogrammes | valeur par défaut du module (`general/locale/weight_unit = kgs`) | |
| Libellés des badges, phrase « Sur les N de la série », « Série terminée » | `LimitedSeries.php` (`__()`), traduisibles dans `i18n/fr_FR.csv` | |

### Fraîcheur des badges (caches)

Magento ne vide ses caches (HTML des vignettes, cache pleine page) que quand un produit change de **statut** de stock. Le module ajoute la purge des tags produit (enfants et parents configurables) :

- après toute réservation MSI — commande, annulation, remboursement, expédition (`Plugin/Inventory/FlushCacheAfterReservations`) ;
- après tout enregistrement de stock — saisie admin, import, déduction (`Plugin/Inventory/FlushCacheAfterSourceItemsSave`) ;
- chaque nuit à 00:05 pour les produits dont la période « nouveau » commence ou finit (`Cron/RefreshNoveltyBadges`, cron `madameaiguille_refresh_novelty_badges`). Le cron Magento doit donc tourner (à vérifier au lot 8).

Conséquence assumée : la page d'une catégorie est régénérée à chaque commande contenant un de ses produits.

## 9. Page catégorie

Templates dans `Magento_Catalog/templates/`, layout `Magento_Catalog/layout/catalog_category_view.xml`. Gabarit une colonne, **sans filtres à facettes** (v1) : les handles `catalog_category_view_type_layered*` sont surchargés dans `Magento_LayeredNavigation/layout/` et le bloc `catalog.leftnav` est retiré.

| Quoi | Où | Comment |
|---|---|---|
| **Titre et description** de la catégorie | Admin › *Catalogue › Catégories* › Contenu | Le titre est centré entre deux filets ornés ; la description (facultative) s'affiche dessous, largeur de lecture limitée. Template `category/header.phtml` |
| **Ordre des catégories** dans le menu et le footer | Admin › *Catalogue › Catégories* (glisser-déposer) | Deux niveaux affichés |
| **Tri par défaut** | Module : `catalog/frontend/default_sort_by = created_at` (Nouveautés) ; direction décroissante forcée dans le layout ; surchargeable par catégorie (*Paramètres d'affichage › Tri par défaut*) | Options proposées : Nouveautés, Prix croissant, Prix décroissant (+ Pertinence sur la recherche). Liste dans `ViewModel/Catalog/Sorting.php` ; `created_at` rendu triable par le patch `MakeCreatedAtSortable` |
| **Produits par page** | Module : `catalog/frontend/grid_per_page = 24` (une seule valeur, pas de limiteur) | Les épuisés sont regroupés **par page** ; 24 évite la pagination sur un catalogue de quelques dizaines de références |
| Carte produit | `product/list/item.phtml` | image 4:5, badge (abrégé sous 768 px), nom, ligne secondaire 13 px (mention de série, sinon description courte, sinon « Deux tailles disponibles »), prix, bouton « Voir le produit » ≥ md ; carte entière cliquable ; épuisée grisée avec bouton inactif « Série terminée ». Pas d'ajout au panier, de comparateur ni de liste d'envies en liste |
| Intertitre « Séries terminées » + encart « Une série terminée vous plaît ? » | `product/list.phtml` | l'encart mène à `/contact` (page du lot 3) |
| Compteur « 4 créations — dont 1 série terminée » et sélecteur de tri | `product/list/toolbar.phtml`, `toolbar/amount.phtml`, `toolbar/sorter.phtml` | barre pleine largeur (`full-bleed`) |
| Pagination | `Magento_Theme/templates/html/pager.phtml` | cibles 44 px, `aria-current`, flèches désactivées jamais masquées |
| Fil d'Ariane | `Magento_Theme/templates/html/breadcrumbs.phtml` | « Accueil / Catégorie » ; page courante non cliquable |
| **Catégorie sans produit** | automatique | « La série est en cours de couture » + bouton vers la boutique (`product/list/empty.phtml`, mode `category`) |

Recherche (`/catalogsearch/result/?q=…`) : même gabarit et même liste (`Magento_CatalogSearch/templates/result.phtml`, layout `catalogsearch_result_index.xml`), en-tête « Résultats pour « terme » », tri par pertinence par défaut. Sans résultat : « Aucune création trouvée », rappel du terme, pastilles vers les catégories de premier niveau, bouton vers la boutique (mode `search`). Attention : OpenSearch est tolérant, « trousse bleue » renvoie les trousses. Pas de « Vouliez-vous dire » : les suggestions orthographiques sont coupées (§32, A8).

« Voir toute la boutique » pointe vers l'accueil : il n'existe pas de page boutique globale (décision à prendre avec Céline, voir le plan).

## 10. Fiche produit

Layout `Magento_Catalog/layout/catalog_product_view.xml` ; templates dans `Magento_Catalog/templates/product/`. Retirés du natif : avis, liste d'envies, comparateur, prix dégressifs, statut de stock natif, boutons de paiement express, « récemment vus », montée en gamme.

| Quoi | Où | Comment |
|---|---|---|
| Nom, accroche, description, caractéristiques, photos, prix, stock, dates de nouveauté | Admin › *Catalogue › Produits* (set « Création », §8) | tout le contenu de la fiche vient du produit |
| **Bloc de rassurance** (expédition, paiement, transporteurs, emballage) | Admin › *Contenu › Blocs › `product_reassurance`* | quatre entrées : icône SVG, titre, texte. À aligner sur les modes réellement activés (lot 5) |
| **Mention sous le prix** | Admin › *Configuration › Madame Aiguille › Catalogue* | voir §8 |
| Encart de rareté / de série (« Plus que 2 exemplaires · Sur les 10 de la série », « 4 exemplaires disponibles sur les 8 ») | automatique (`LimitedSeries`) | textes dans `product/view/product-info.phtml` |
| **Sélecteur de taille** | automatique sur un configurable | swatch texte natif Hyvä restylé (`Magento_Swatches/templates/product/…`, `components/swatches.css`) : option épuisée grisée, barrée, annotée « Épuisé » ; le bouton d'achat reste inactif tant qu'aucune taille n'est choisie |
| **Quantité plafonnée au stock** | automatique | `product/view/quantity.phtml` : − / +, plafond = stock restant (celui de la taille choisie sur un configurable), « Stock maximum atteint » |
| Encart « Une question sur le tissu ou le motif ? » | textes dans `product-info.phtml` | lien vers `/contact?product=<sku>` : le module Contact valide le SKU et préremplit le produit concerné s'il est actif et visible |
| Fiche **épuisée** | automatique | photo grisée, badge, bouton inactif « Série terminée », encart « Ce modèle vous plaît ? » vers le contact, suggestions retitrées « Disponible en ce moment » |
| **Envoi des photos en WebP** | Admin › produit › *Images et vidéos* | Magento 2.4.9 refuse le WebP et ne sait pas le redimensionner. Un WebP envoyé dans la galerie est donc **réécrit en JPEG** (qualité 90, zones transparentes sur fond blanc) avant que Magento ne le lise : `Theme/Plugin/Catalog/ConvertWebpGalleryUpload.php` et `Theme/Model/Catalog/WebpToJpeg.php` (`etc/adminhtml/di.xml`). Côté navigateur, `Theme/view/adminhtml/web/js/media-uploader.js` est une copie du téléverseur de Magento qui ajoute `webp` pour la galerie produit seulement, le navigateur d'images CMS restant inchangé ; `MediaUploaderCopyTest` échoue si l'original change à une mise à jour. Un WebP animé n'est pas converti et reste refusé |
| Galerie | `product/view/gallery.phtml` (copie du parent, JS intact) + `etc/view.xml` | 4:5, badge sur l'image, bouton « Agrandir » (lightbox natif), miniatures sous l'image à toutes les largeurs, pas de flèches sur la vue principale |
| Description / Caractéristiques | `product/view/details.phtml` + `ViewModel/Product/Characteristics.php` | deux colonnes ≥ md, accordéons `<details>` en dessous ; lignes Composition, Dimensions, Poids, Série, Entretien |
| « Vous aimerez aussi » | Admin › produit › *Produits liés* (onglet « Produits liés, ventes incitatives… », section **Produits liés**) | slider natif restylé (`product/slider/product-slider.phtml`), quatre produits maximum, cartes du listing |
| Barre d'achat collante (mobile) | `product-info.phtml` | apparaît quand la galerie sort de l'écran ; même formulaire |
| Fil d'Ariane | `product/view/breadcrumbs.phtml` | rendu côté client par Hyvä : la catégorie affichée dépend de la page d'où l'on vient |
| Données structurées et partage | `product/view/structured-data.phtml` + `ViewModel/Product/StructuredData.php` (JSON-LD `Product`, lot 10) ; Open Graph natif de Hyvä (`catalog_product_opengraph.xml`) | identiques pour tous les visiteurs ; détail et test Google au §31 |

Écarts assumés par rapport à la maquette : pas de sous-libellé « 18 × 12 cm » dans les boutons de taille (dimensions dans Caractéristiques) ; pas de champ « Être prévenue » ciblé sur la fiche épuisée (la newsletter activée au lot 3 est généraliste) ; WebP non généré (reporté, voir plan).

## 11. Recette du catalogue

- Toujours vérifier à **1440 et 390 px**.
- Un produit sans poids ne peut plus être enregistré (attribut requis) ; contrôle global à passer avant mise en production (plan de tests §4).
- Après une commande de test (lot 4+), la vignette et la fiche doivent afficher le nouveau stock **sans vider de cache** (§8, fraîcheur).
- Pour tester un état vide : désactiver temporairement des produits, ou créer puis supprimer une catégorie **dans l'admin**.

## 12. Jeux de données de test

`docs/jeux-de-donnees/` : `categories.php` (arborescence des maquettes, sans suppression) puis `produits-test.php` (treize produits couvrant tous les états, photos des maquettes copiées sous `pub/media/madameaiguille/photos-test/`). Détail et règles dans le README du dossier. Ces scripts ne sont jamais exécutés en production.

## 13. Page de contrôle `/styleguide`

Route `styleguide` (module, `etc/frontend/routes.xml`), contrôleur `Controller/Index/Index.php` — **404 en mode production**. Layout `MadameAiguille_Theme/layout/madameaiguille_styleguide_index_index.xml`, template `MadameAiguille_Theme/templates/styleguide.phtml`. Tenir la page à jour à chaque nouveau composant : c'est la référence visuelle de recette. Sections lot 2 : carte produit (cinq états), fil d'Ariane, pagination, sélecteur de quantité, sélecteur de taille, états vides. Section lot 4 : barre de franco dans ses trois états (calculée par le vrai ViewModel), ligne de panier normale / rare / devenue incommandable, récapitulatif et pied de mini-panier. Section lot 7 : tableau des six statuts avec leur état Magento, une carte de commande par statut, les deux frises de suivi (livraison et retrait) et la navigation du compte — tout y est produit par `ViewModel\Styleguide\OrderStates`, qui fait passer des commandes d'exemple **non enregistrées** par le vrai `Order\Progress`. Les photos des cartes viennent de `pub/media/madameaiguille/photos-test/` (jeu de données, dev uniquement).

## 14. Checkout — Luma fallback (lot 6a)

Installé le 10/09/2026 sur `lot-6a-checkout`, depuis `lot-2-catalogue` (`6877562`) : **`hyva-themes/magento2-luma-checkout` 1.1.7**, dépendance **`hyva-themes/magento2-theme-fallback` 1.0.4**, licences OSL-3.0. Deux installations, aucune mise à jour ni suppression d'autre paquet. La contrainte Composer est `^1.1`, les versions exactes sont verrouillées dans `shop/composer.lock`. Modules activés dans `shop/app/etc/config.php` : `Hyva_LumaCheckout` et `Hyva_ThemeFallback`.

Commandes exécutées depuis `shop/` :

```bash
composer require hyva-themes/magento2-luma-checkout
bin/magento setup:upgrade --keep-generated
bin/magento cache:flush
```

L'accès au Packagist Hyvä utilise la configuration Composer globale non versionnée. Aucun identifiant n'est recopié dans le projet. Aucun moyen de paiement n'a été installé ou configuré.

### Fonctionnement et configuration

**Correction du plan initial : le fallback change le thème de la page entière**, via `Hyva\ThemeFallback\Model\ThemeSwitch::switchToFallback()`. Le checkout utilise donc le layout Luma simplifié (logo Luma, lien de connexion, copyright), **pas le header/footer du thème enfant Hyvä**. Le module Luma Checkout fournit les réglages ; le module Theme Fallback réalise la bascule. Aucun habillage n'est livré au lot 6a.

| Quoi | Où | Valeur / fonctionnement |
|---|---|---|
| Activer le fallback | Admin › *Stores › Configuration › Hyva Themes › Theme Fallback › General Settings › Enable* | `hyva_theme_fallback/general/enable = 1` |
| Thème du checkout | même écran, *Theme full path* | `hyva_theme_fallback/general/theme_full_path = frontend/MadameAiguille/checkout` depuis le lot 6b |
| Routes concernées | même écran, *Apply fallback to requests containing* | `hyva_theme_fallback/general/list_part_of_url` : conserver les valeurs système décrites ci-dessous |
| Commande invité | Admin › *Stores › Configuration › Sales › Checkout › Checkout Options › Allow Guest Checkout* | `checkout/options/guest_checkout = 1`, valeur effective vérifiée pour la vue `default` |
| Valeurs structurelles | `vendor/hyva-themes/magento2-luma-checkout/src/etc/config.xml` (lecture seule) | Les valeurs natives suffisent ; aucune surcharge en base ajoutée. Une future valeur propre au projet ira dans `MadameAiguille_Theme/etc/config.xml` |

Les routes système de la version 1.1.7 sont `/checkout/index`, `paypal/express/review`, `paypal/express/saveShippingMethod`, `paypal/transparent/redirect`, `paypal/transparent/response` et `customer/ajax/login`. Les routes PayPal sont fournies par le paquet : leur présence **n'active pas un paiement**. Le matching porte notamment sur la route Magento résolue : `/checkout/` correspond à `checkout/index/index`. Ne pas élargir la règle à tout `checkout`, sinon le panier et les pages de résultat basculeraient aussi vers Luma. Après modification : `cache:flush`.

### Surcharges du lot 6b

Le lot 6b a créé `shop/app/design/frontend/MadameAiguille/checkout/`, **second thème enfant de `Magento/luma`**, et versionné son chemin dans `MadameAiguille_Theme/etc/config.xml`. Les fichiers du thème Hyvä `MadameAiguille/default` ne sont pas hérités par Luma. Les pages de succès et d'échec restent Hyvä ; elles sont les seules pages de commande habillées dans `default`. Détail des fichiers effectivement livrés : §27.

| Besoin | Emplacement dans le thème Luma enfant |
|---|---|
| Déclaration | `theme.xml` avec parent `Magento/luma`, `registration.php` |
| Structure, arguments `jsLayout`, logo du tunnel | `Magento_Checkout/layout/checkout_index_index.xml` ; fusion ciblée avec le layout natif |
| Templates Knockout | `Magento_Checkout/web/template/` en conservant le chemin relatif du template natif : `shipping.html`, `payment.html`, `summary/...` |
| Champs UI partagés, uniquement si nécessaire | `Magento_Ui/web/templates/...` (attention au pluriel `templates`) |
| Variables et styles LESS | `web/css/source/_theme.less`, `web/css/source/_extend.less` ; extension ciblée possible dans `Magento_Checkout/web/css/source/_extend.less` |
| Fontes et traductions | `web/fonts/` avec les WOFF2 fournis tels quels et licences ; `i18n/fr_FR.csv` propre au thème Luma |

Références en lecture seule : `vendor/magento/module-checkout/view/frontend/web/template/`, `vendor/magento/theme-frontend-luma/Magento_Checkout/web/css/source/`, et les README de `vendor/hyva-themes/magento2-{luma-checkout,theme-fallback}/`. Les templates UI génériques viennent de `vendor/magento/module-ui/view/base/web/templates/`. Luma compile du **LESS**, pas le Tailwind du thème Hyvä. Les styles générés vivent dans `pub/static/frontend/<Vendor>/<theme>/<locale>/css/` et ne se modifient pas directement. En production, leur génération passe par `setup:static-content:deploy`.

### Composants ajoutés au lot 5

Sous la liste des modes de livraison (région native `shippingAdditional`) : carte Mondial Relay, rendez-vous de retrait, case « Emballage et message cadeau » et sa carte (lot 11, §32) ; dans le récapitulatif, la ligne d'emballage. Livrés fonctionnellement par `MadameAiguille_Checkout` (§26), puis habillés au 6b par les surcharges `MadameAiguille_Checkout/web/template/{relay-point,pickup-slot,gift-wrap}.html` et `summary/gift-wrap.html` du thème checkout (§27).

### Recette technique du 10/09/2026

- Ajout depuis `/sac-aurora-verveine.html` : une unité de `MA-SAC-VER`, puis accès invité à `/checkout/#shipping` ; formulaire d'adresse et tarif natif Flat Rate existant affichés. Aucune commande créée.
- Contrôle visuel du checkout à **1440 et 390 px**, via le navigateur Chromium intégré à Codex (utilisé à la place de la commande Chrome headless du brief). Le branding Luma et les libellés partiellement anglais sont attendus avant le lot 6b. Le pays par défaut États-Unis et le tarif existant sont à reprendre au lot 5.
- Comparaison des scripts du DOM : accueil `/`, catégorie `/petits-sacs.html` et panier `/checkout/cart/` chargent Alpine du thème Madame Aiguille, **aucun script RequireJS/Knockout** ; le checkout charge `requirejs/require.js` et `knockoutjs/knockout.js` sous `frontend/Magento/luma/fr_FR/`. Aucune erreur JavaScript relevée au chargement du checkout.
- Régression du module : **10 tests, 28 assertions**. La commande habituelle signale l'absence de `allure/allure.config.php` ; relance avec `--no-extensions` réussie, sans changement du code de test.
- **Pierre a validé le lot 6a après avoir passé une commande**, puis autorisé le lot 3. Le moyen de paiement et les détails de cette commande n'ont pas été relevés par l'agent ; la recette des prestataires, de la connexion pendant le tunnel et des transporteurs reste dans les lots correspondants.

## 15. Commandes utiles

```bash
bin/magento cache:flush                      # après un nouveau layout, une route, une section system.xml
bin/magento cache:clean full_page block_html # après modification d'un template ou d'un bloc CMS
bin/magento setup:upgrade --keep-generated   # nouveau module, nouveau data patch
bin/magento setup:di:compile                 # OBLIGATOIRE après un nouveau plugin : --keep-generated fige la liste des plugins
bin/magento config:set <chemin> <valeur>     # ex. design/footer/copyright "…"
bin/magento indexer:reindex                  # après création de catégories/produits par script
bin/magento cron:run --group=default         # exécuter les crons (dont le badge Nouveauté) à la main
vendor/bin/phpunit --no-extensions -c dev/tests/unit/phpunit.xml.dist app/code/MadameAiguille   # tests des modules
bin/magento madameaiguille:shipping:import-rates [--dry-run]   # grille de frais de port au poids (§26)
bin/magento madameaiguille:catalog:check-weight                # produits activés sans poids : à passer avant chaque mise en production
bin/magento madameaiguille:env:check [--serveur] [--noindex]    # configuration effective de l'environnement (§29)
```

Sur le serveur, toute commande Magento tourne sous l'utilisateur du pool : `sudo -u madame-aiguille php /var/www/madame-aiguille/current/bin/magento …` (§29). Inventaire complet des commandes maison, scripts et déploiement : `docs/commandes-et-deploiement.md`.

## 16. Conventions rappelées

- Escaping systématique (`$escaper->escapeHtml/Url/HtmlAttr/Js`), `__()` sur tous les textes, zéro logique métier dans les `.phtml` (→ ViewModel déclaré en layout XML).
- Aucune valeur hexadécimale ni classe arbitraire de couleur dans un template : uniquement des tokens.
- Alpine pour l'interface, jamais pour recalculer une donnée serveur.
- Un fichier de layout par handle. Surcharger un template entier seulement si le layout ne suffit pas.
- Toute surcharge visuelle frontend appartient au thème enfant : layouts, `.phtml`, Tailwind/CSS, assets et templates JavaScript. `app/code` porte la logique et les valeurs par défaut, jamais le rendu personnalisé livré à la boutique.
- Commits atomiques en français, un par étape cohérente.
- Toute règle liée au stock ou aux séries limitées passe par `ViewModel\Product\LimitedSeries` — jamais de `getQty()` ni de comparaison de seuil dans un template.
- Toute règle liée à un statut de commande passe par `ViewModel\Order\Progress` — jamais de `switch` ni de comparaison de code de statut dans un template.
- Pour tester un état vide ou une suppression : l'admin, pas un script.

## 17. Journal des livraisons

| Lot | Contenu | Commits |
|---|---|---|
| 1 — Fondations | dépôt, thème enfant, chaîne Tailwind, fontes, tokens, composants, styleguide, module, header, footer | `62dca83` → `7af01df` |
| 2 — Catalogue | attributs et set « Création », jeu de données, ViewModel LimitedSeries, view.xml 4:5, page catégorie, fraîcheur des badges, fiche produit, états vides, styleguide et documentation | `92500b5` → `ccabeab` + documentation |
| 6a — Checkout | installation Luma fallback 1.1.7 + Theme Fallback 1.0.4, contrôle invité et isolation des scripts, documentation des surcharges 6b ; validé par Pierre après une commande | `7f46bb1` |
| 3 — Accueil et CMS | titres partagés, accueil éditable, newsletter, pages CMS et Nos tissus | `bdc1169` → `0522185` |
| 3 — Contact et états vides | module Contact, pièce jointe privée, 404 interactive, panier vide, styleguide et recette transversale | `dfb6b45` → `6cbe5cc` |
| 3 — Identité visuelle | logos officiels header/footer, favicon carré multi-tailles, rendu Contact replacé dans le thème enfant | `9c48987` |
| 4 — Panier et mini-panier | ViewModels Cart (franco, stock, récapitulatif, options), plugin customer-data, page panier, récapitulatif et estimateur, mini-panier en tiroir, traductions des messages de stock, styleguide et documentation | `3316965` → `eb54441` |
| 7 — Statuts de commande | six statuts par data patch idempotent, `Model\Order\StatusConfig`, ViewModel `Order\Progress` (phrase d'avancement, badge, frise datée) et ses tests | `d889482` |
| 7 — Compte client | navigation restylée avec l'identité de la cliente, tableau de bord, commandes en cartes, détail avec frise, formulaires, retrait de l'assistance distante, dictionnaire `fr_FR.csv` | `b4c1f86` |
| 7 — Emails | enveloppe commune header/footer aux couleurs de la marque, styles LESS email, notifications « paiement reçu » et « prête pour retrait » (observateur + envoi configurable), accusé de réception du contact réaligné | `635efa5` |
| 7 — Styleguide et documentation | états du compte sur `/styleguide` via `ViewModel\Styleguide\OrderStates`, sections §21 et §22, mémo Céline complété | `8f33ac5` → `8f2c4c4` |
| 7 — Correction (11/09/2026) | identifiants des deux gabarits d'email alignés sur le chemin de configuration : sans cela, la page *Emails de vente* de l'administration ne s'ouvrait plus du tout | `62d7647` |
| 5 — Préparation (09/10/2026) | contenus génériques des quatre pages juridiques par data patch non destructif, styles CMS des listes, définitions et bandeau de brouillon | `5a23cb8` |
| 5 — Spike et socle (09/10/2026) | spike Mondial Relay ; zone FR/BE/LU/MC, origine Saint-Épain, TVA FR, chèque coupé, Mollie restreint, message cadeau | `8982ecb` → `718f8bc` |
| 5 — Livraison | grille au poids versionnée et commande d'import, franco à 60 € depuis le seul seuil du panier, contrôle des poids | `0171883` → `871c67d` |
| 5 — Tunnel | module `MadameAiguille_Checkout` : point relais Mondial Relay, retrait payé sur place, statuts câblés sur Mollie et l'expédition, rendez-vous de retrait avec réservation, emballage cadeau | `94d5aca` → `cede240` |
| 5 — Affichage et recette | rassurance, pied de page, bandeau, mention de TVA (PDF, emails, prix), TikTok, lignes longues | `acf530c`, `f1201b7`, `c236760` + documentation |
| 6b — Socle (09/10/2026) | thème Luma enfant, fontes et licences, logo, tokens LESS, fallback, captures avant / socle | `3416d43` |
| 6b — Tunnel et consentements | étapes et récapitulatif, composants du lot 5, clavier du relais, traductions, accord CGV natif, newsletter native facultative et tests | `2a1db4f` |
| 6b — Confirmations | succès retrait / relais, échec, inscription native après commande, vrais ViewModels dans le styleguide | `670dfdf` |
| 6b — Newsletter | respect du réglage d’inscription invitée, rattachement au compte des clientes connectées, tests ciblés | `342bc19` |
| 6b — Récapitulatif final | mention des montants estimatifs, espacement, dernières clés de traduction | `2f82598` |
| 6b — Correctif de recette | chargement Leaflet unique, récapitulatif natif du paiement relais rétabli, contrôle console et captures | `f80ceaf` |
| 6b — Recette et documentation | captures finales, administration, limites, mémo Céline et plan v2.8 | `92a96f6` |
| 6b — Passage de relais | prompt de reprise 8a écrit après fusion et publication, avec état vérifiable et pièges du 6b | `docs/prompts/prompt-lot8a.md` (commit de passage de relais) |
| Langue française (09/10/2026) | paquet `community-engineering/language-fr_fr`, clés Hyvä manquantes, lignes d'adresse du tunnel, sujets d'e-mails, titre de livraison de l'admin, §28 | `e6c8e3d` → documentation |
| 8a — Contrôle d'environnement (09/10/2026) | commande `madameaiguille:env:check`, lecture de la configuration effective, profils local / serveur / non indexé, tests | `276f162` |
| 8a — Provisionnement (10/10/2026) | scripts `deploy/serveur/` 10 à 60 : dépôts, MariaDB 12.3, PHP 8.5, OpenSearch 3, Varnish 7, Valkey à la place de Redis | `fd1e19b` |
| 8a — Installation neuve | patches d'identité de la boutique et des moyens Mollie provisoires, sites / boutiques / thèmes figés dans `config.php` | `74bcfb9` |
| 8a — Build et bascule | workflow GitHub *Déploiement*, fontes Fontshare vérifiées, `deploy/bascule.sh`, hébergement (70), installation (80), double authentification | `04fd144` |
| 8a — Mise en ligne | installation du 10/10/2026 sur `madame-aiguille.fr`, SMTP Brevo, clés Mollie, recette écrans, `docs/recettes/lot-8a.md` | `090e1ba` + documentation |
| 8a — Accès à l'administration | IP autorisées ou mot de passe HTTP après l'alerte Chrome « Site dangereux » | `dbb251f` |
| 8a — Clôture | workflow manuel seul, actions sur Node 24, documentation, plan v3.0, prompt du lot 8 | commit de clôture |
| Correctif accueil (09/10/2026) | hero centré et plafonné à 1440 px dans le thème ; contrôles à 1440, 390 et 2560 px, CSS servi identique au build ; recette `docs/recettes/correction-hero.md` | `8316318` |
| 8 — Hygiène (14/10/2026) | moyens Mollie restreints, `<title>` de l'accueil, espace de la connexion, script du compte RabbitMQ `guest`, Magento Analytics / export Commerce / Payment Services coupés | `f1be549`, `67be41f`, `8f953ab`, `1d7dd31` |
| 8 — Mondial Relay (23/10/2026) | code enseigne du compte pro saisi en configuration (non versionné), identifiants API consignés pour une automatisation future | `b7fe66f`, `33c3b19` |
| 8 — Mollie retiré (23/10/2026) | paquets en `replace`, ligne cadeau, patches et contrôle Mollie supprimés ; anciennes commandes lisibles par substitution native | `f59e89f` |
| 8 — Stripe (23/10/2026) | `stripe/module-payments` 4.7.1 sans Tax, défauts du module Checkout, retraits Hyvä, statuts par défaut, pages juridiques, `env:check` ; paiement recetté en local | `bba5407` + documentation |
| 8 — Retrait payé en ligne ou sur place (30/10/2026) | `RestrictPaymentToDelivery` ne retire plus que le paiement sur place hors retrait, libellés « Carte bancaire en ligne » / « Paiement sur place (carte ou espèces) », email « Prête pour retrait » selon le règlement, CGV et page Livraison alignées | `fb7c6f3` |
| 8 — Email « Prête pour retrait » (30/10/2026) | `{{depend}}` imbriqués remplacés par `{{if}}` : l'email avec rendez-vous ne pouvait pas partir (défaut du lot 5) | `5f22d40` |
| 8 — Libellé du retrait, Apple Pay / Google Pay (30/10/2026) | « Sur rendez-vous à l'atelier de Saint-Épain (37800) » ; emplacement express « Checkout, within payment form » seul, sans quoi Apple Pay et Google Pay sont masqués ; `env:check` affiné | `dd3b5d2` |
| 8 — « Prête pour retrait » avant paiement (30/10/2026) | statut rattaché aussi à l'état `new`, frise propre au paiement sur place | `76ff31f` |
| 8 — CGV et confidentialité (30/10/2026) | cinq moyens de paiement (`ListPaymentMethodsInTerms`), Klarna dans la confidentialité (`NameKlarnaInPrivacyPage`) | `6bdfb7a`, `9edd7a2` |
| 8 — Back-office de Céline (02/11/2026) | rôle « Atelier » (`CreateWorkshopRole`), droit de double authentification (`AllowWorkshopTwoFactorAuth`), seuil de stock faible à 2 (`SetLowStockThreshold`), guide illustré `docs/guide-back-office.md` | `b9fb8a2`, `2d71795`, `e7c2502`, `87a5424` |
| 8 — Ouverture des ventes (02/11/2026) | robots `INDEX,FOLLOW`, `robots.txt`, sitemap quotidien dans `pub/media`, page de confidentialité anglaise désactivée, bascule et `env:check` sans `--noindex`, `deploy/serveur/95-ouverture-ventes.sh` | `ce010ba` |
| 8 — Mondial Relay définitif (02/11/2026) | grille FR / MC (tarif pro ×1,2) et BE / LU (prix publics TTC), bornes « jusqu'à » respectées, emballage type de 0,2 kg ajouté au poids (`AddPackagingWeight`) | `08dddad`, `7b3c73b` |
| 8 — Recette Stripe sur le serveur (23 et 30/10/2026) | clés et webhook vérifiés, commande relais + cadeau, carte refusée et 3-D Secure, emails reçus, remboursement par avoir en ligne ; cinq moyens de paiement et passage en live consignés ; catalogue réel de Céline (script) | `73dee79`, `905aadc`, `d860004`, `92bc1cd`, `ba47770`, `725fed5`, `36503c7` |
| 8 — Retrait payé sur place, recette (30/10/2026) | commande locale et serveur payées sur place, « Prête pour retrait » avant paiement ; feuille Tailwind compilée avec Node 26 ; copies d'`env.php` ignorées | `4f7625b`, `5e32650`, `1e42f54` |
| 8 — Serveur (02/11/2026) | compte RabbitMQ `guest` supprimé, ouverture et import de la grille Mondial Relay constatés ; documentation détaillée de l'ouverture et du back-office | `2930fe5`, `21cd104`, `bdf27fa` |
| 8 — Site de documentation (02/11/2026) | `docs-site/` (VitePress 1.6.4) : `guide-magento.pierrebultez.com` généré depuis `docs/guide-back-office.md`, `documentation-theme.md` et `commandes-et-deploiement.md`, une page par section, liens « §N » ; `96-guide-magento.sh`, `docs-site/publier.sh` | `d531e73` |
| 8 — Recettes restantes (02/11/2026) | reCAPTCHA refusé côté serveur sans jeton (quatre formulaires), écrans du serveur à 1440 et 390 px, newsletter, compte, mot de passe oublié, Apple Pay / Google Pay / Bancontact / Klarna ; photo de contact de 3,7 Mo acceptée après `client_max_body_size` sur le bloc backend (`97-taille-envois.sh`) | `66916e8`, `f73b6d7`, `39d4aa9` |
| 8 — Qualité (02/11/2026) | Lighthouse : images de l'accueil et de « Nos tissus » en WebP (3,6 Mo → 129 Ko, `UseWebpHomeImages`), méta-description de repli des catégories (`CategoryMetaDescriptionFallback`) ; accueil mobile de 75 à 99, SEO des catégories de 92 à 100 | `d93260e`, `111ceb3`, `15b0246` |
| 8 — Identité définitive (02/11/2026) | logo vectoriel (en-tête, pied de page, tunnel, PNG pour les emails), favicon et icônes « aiguille et fil », logos officiels des paiements, réseaux et livraisons au footer | `b7ac1d7`, `80fd8fa` |
| 8 — Site de documentation, suite (02/11/2026) | pages revalidées à chaque visite (`98-cache-guide.sh`), page « Lighthouse » façon PageSpeed Insights (`docs/audits/lighthouse.json`, `resumer-lighthouse.mjs`), §23 renommé et journal complété | `76f05b7` + commit de la page |
| 8 — Clôture (02/11/2026) | contrôles finaux (129 tests unitaires, PHPCS sans erreur sur les 39 fichiers PHP du lot, `env:check --serveur` à 0 erreur et 0 avertissement), **guide d'exploitation** `docs/guide-exploitation.md` publié sur le site de documentation, plan v3.3, fusion dans `main` | commit de clôture |
| 9 — Ouverture (03/11/2026) | cahier des charges de la mesure d'audience Matomo (plan v3.4) et prompt `docs/prompts/prompt-lot9.md` ; aucun code | commit du prompt |
| 9 — Serveur Matomo (03/11/2026) | `deploy/serveur/99-matomo.sh` et ses gabarits : Matomo 5.14.2 à signature GPG vérifiée, utilisateur, pool PHP 8.5 et base dédiés, nginx durci, certificat, cron `core:archive` ; joué par Pierre, puis rejoué pour refuser `/console` et `/tests/` ; assistant, comptes et réglages CNIL faits par Pierre | `6a4c1c6`, `86e10f7` |
| 9 — Module `MadameAiguille_Analytics` (03/11/2026) | balise externe sans cookie dans `head.additional` (vitrine et tunnel), recherche interne et 404, origine Matomo ajoutée à la CSP depuis la configuration, opposition et sous-section « Mesure d'audience » de la page Confidentialité, *Rapports › Statistiques du site*, `env:check` ; PR #17, version `604e5ef` ; réglages posés par `config:set` | `b87e83f`, `7288ad3`, `ad9627c` |
| 9 — Conformité et recette (03/11/2026) | grille d'auto-évaluation CNIL `docs/conformite/matomo-cnil.md` ; recette de production (balise sur sept écrans, mesures reçues en 204, aucun cookie `_pk_*`, aucune erreur CSP à 1440 et 390 px, HTML identique pour deux visiteurs), opposition recettée, Lighthouse de 98 à 100 | `e6efdac` + commit de clôture |
| 9 — Statistiques dans un nouvel onglet (03/11/2026) | *Rapports › Statistiques du site* ouvre Matomo dans un nouvel onglet (`target="_blank"` du `menu.xml`, demande de Pierre) | commit du lien |
| 10 — Ouverture (06/11/2026) | cahier des charges de l'assistant IA des fiches produits (plan v3.6) et prompt `docs/prompts/prompt-lot10.md` ; aucun code | commit du prompt |
| 10 — SDK et socle (06/11/2026) | `anthropic-ai/sdk` 1.6.0 ; module `MadameAiguille_AiAssistant` : réglages vides par défaut, clé chiffrée, ACL, client Claude (Haiku 5.5 et effort fixés dans le code), plafond quotidien, journal sans contenu ; nettoyeur HTML ; patch Page Builder et descriptions vidées ; `env:check` | `b86b340`, `e1637c9`, `34b0db2`, `bc97548`, `de60c73` |
| 10 — Rédaction guidée (06/11/2026) | consigne et schémas JSON, exemple de référence proposé à Céline, contexte produit, photos réduites, service d'analyse et de génération, client doublé local, actions `analyser` et `generer`, modifier et panneau du formulaire produit ; corrections après recette dans l'administration | `5127996`, `ce123ce`, `10d5719`, `8135581`, `b081121`, `883f916` |
| 10 — Référencement (06/11/2026) | JSON-LD `Product` de la fiche (`StructuredData`), Open Graph de Hyvä vérifié, test des résultats enrichis de Google | `32c2025`, `7003d71` |
| 10 — Mise en ligne et recette (06/11/2026) | PR #20, version `f2fb67b` ; clé saisie et assistant activé par Pierre ; recette sur une copie désactivée de CT-1 et sur TC-1, consigne resserrée, panneau placé au-dessus de la description ; documentation (§31, guides, guide d'exploitation v1.2) | `b30163e`, `8e2d74a` + documentation |
| Photos WebP (07/11/2026) | la galerie produit accepte le WebP, converti en JPEG à l'envoi (`ConvertWebpGalleryUpload`, copie du téléverseur limitée à la galerie), demande de Pierre | commit de la conversion |
| 10 — Modèle ADE-FU (07/11/2026) | l'assistant suit la description du cabas Adèle : consigne réécrite (sections `h2`, encadré, tableau, foire aux questions, atelier), nettoyeur élargi, exemple de référence, aperçu stylé ; décisions de Pierre sur la voix, la conclusion et le tableau | commit du modèle |
| 10 — Consigne après essai (07/11/2026) | essai sur TC-1 : Céline jamais nommée à la troisième personne, aucune intention ni raison de choix inventée | commit de la consigne |
| 11 — Ouverture (07/11/2026) | lot 10 clos ; liste de bugs et de questions de Pierre transformée en cahier des charges (plan v3.8, section « Lot 11 ») et prompt `docs/prompts/prompt-lot11.md` ; aucun code | commit d'ouverture |
| 11 — A, corrections (08/11/2026) | PR #27 : récapitulatif du tunnel (A1), fenêtre et 500 de la connexion du tunnel en PHP 8.5 (A2), « Récemment commandé » retiré (A4), région plus présélectionnée (A5), recherche en fondu (A6), lien Instagram en nouvel onglet (A7) | `e08aac5`, `36e8a55`, `30591c6`, `58c08ae`, `cf3e50d`, `efa516d`, `801a95c` |
| 11 — B, option cadeau unifiée (08/11/2026) | PR #28 et #29 : « Emballage et message cadeau » à l'étape Livraison, carte obligatoire enregistrée en message cadeau natif, garde à la commande, bouton du panier retiré (A3), encart dans le compte, les emails, l'administration et les PDF | `0f05241`, `61acfc1`, `520ab5a`, `c726c2d`, `3cbc10f` |
| 11 — C3, rendez-vous de l'accueil (08/11/2026) | PR #30 : grille *Nouvelles de l'atelier (accueil)*, rendez-vous à venir sous `home_actualities`, purge à l'enregistrement et chaque nuit | `cacf9c1`, `198e79c`, `f152f39` |
| 11 — Contrôles et suites (08/11/2026) | PR #31 : `env:check` contrôle le reCAPTCHA de la connexion ; PR #32 : alias `mage` enregistré dans `~/.bash_aliases` ; PR #33 : région masquée effacée à l'enregistrement d'une adresse | `8a607dd`, `191d1c5`, `bf2f8d0` |
| 11 — Documentation (08/11/2026) | §32, sections touchées, mémo, guides, plan v3.9, guide d'exploitation v1.3 ; site de documentation publié | `b29afa5` |
| 11 — CGV (08/11/2026) | libellé de l'option cadeau validé par Céline ; option décrite dans l'article 4 de la CGV (`DescribeGiftOptionInTerms`) | `9f7ed1c` |
| 11 — CGV, réinsertion (09/11/2026) | paragraphe de l'option absent de `/cgv` en production : la page y a été enregistrée depuis Page Builder le 07/11/2026 (ancien texte dans un bloc « Code HTML », balises encodées) et l'ancre n'était plus trouvée. `withClause` reconnaît cette forme ; `RestoreGiftOptionInTerms` (sans effet) puis `InsertGiftOptionInPageBuilderTerms` | `b090502`, `cc8c933` |

## 18. Formulaire de contact

La page `/contact` est fournie par le module `MadameAiguille_Contact`. Sa logique reste dans `app/code/MadameAiguille/Contact` et sa surcharge visuelle dans `app/design/frontend/MadameAiguille/default/MadameAiguille_Contact`. Les encarts de la colonne de droite sont des blocs CMS modifiables depuis **Contenu > Éléments > Blocs** :

- `contact_help` pour les informations pratiques ;
- `contact_locations` pour les marchés, congés et annonces.

Le formulaire accepte une photo JPG ou PNG de 5 Mo maximum. Le type MIME est contrôlé sur le serveur et le fichier reçoit un nom aléatoire dans `var/madameaiguille/contact`, hors du répertoire public. Une tâche cron purge chaque jour les fichiers arrivés à échéance. La durée, fixée à 30 jours par défaut, se règle dans **Boutiques > Configuration > Général > Madame Aiguille > Formulaire de contact**.

Le lien depuis une fiche produit utilise `/contact?product=SKU`. Lorsque le produit est actif et visible, son nom, son image et sa référence sont présentés au-dessus du message.

Les emails reprennent l’expéditeur et le destinataire du module Contact natif de Magento. Un premier email avec la pièce jointe est adressé à la boutique, puis un accusé de réception est envoyé au visiteur. La protection reCAPTCHA se configure avec le mécanisme Magento/Hyvä habituel.

Les textes génériques des blocs CMS doivent être remplacés par les contenus validés par Céline avant la mise en production.

## 19. États vides : 404 et panier

| Écran | Où modifier le rendu | Comportement |
|---|---|---|
| 404 | `Magento_Cms/templates/default/no-route.phtml` et `theme/page-empty.css` | Conserve le statut HTTP 404, passe en une colonne et propose l’accueil ou le contact. L’interaction « Tirer doucement sur le fil » fonctionne au clic et au clavier ; les animations sont coupées avec `prefers-reduced-motion`. |
| Panier vide | `Magento_Checkout/templates/php-cart/noItems.phtml` et `Magento_Checkout/layout/checkout_cart_index.xml` | Retour vers l’accueil et deux nouveautés disponibles au maximum, obtenues avec la même collection et la même carte produit que l’accueil. Aucun produit épuisé n’est proposé. |
| Démonstrations | `/styleguide`, section « États vides » | Les aperçus appellent les vrais templates 404 et panier. Le formulaire Contact dispose aussi de son aperçu complet dans la section dédiée. |

La 404 n’utilise pas le contenu de la page CMS `no-route` installée par Magento : le handle `cms_noroute_index` retire explicitement son gabarit afin qu’un ancien texte anglais ou une mise en page à deux colonnes ne réapparaisse pas. Le titre et les textes de cet état relèvent donc du code du thème.

Les recommandations du panier sont automatiques. Pour modifier les produits proposés, renseigner les dates **Définir le produit comme nouveau à partir de / jusqu’au** dans la fiche produit ; les règles et la purge de cache sont identiques au bloc Nouveautés de l’accueil.

## 20. Panier et mini-panier

Le panier vide relève du lot 3 (§19). Cette section traite le panier contenant des articles, le mini-panier et l'estimation des frais de port.

### Où modifier quoi

| Quoi | Où | Comment |
|---|---|---|
| **Seuil de livraison offerte** | Admin › *Stores › Configuration › Général › Madame Aiguille › Panier › Seuil de livraison offerte* | Défaut **60 €** depuis le lot 5 (49 € auparavant). **0 masque la barre et supprime le franco.** C'est aussi ce seuil qui rend le point relais gratuit au checkout (§26) : barre et tarif ne peuvent plus diverger |
| **Champ code promo** | même écran, *Afficher le champ code promo* | Masqué par défaut : un champ ouvert donne à celles qui n'ont pas de code le sentiment de payer trop cher. À activer le jour où une règle de panier existe. Un coupon déjà appliqué reste toujours affiché et retirable, même réglage désactivé |
| **Rassurance sous le bouton de commande** | Admin › *Contenu › Blocs › `cart_reassurance`* | Deux lignes : paiement et délai d'expédition. Textes éditables, à aligner sur les prestataires réellement activés (lot 5) |
| **Emballage et message cadeau** | Admin › *Stores › Configuration › Général › Madame Aiguille › Emballage cadeau* | Lot 11 : plus de bouton « Options cadeau » dans le panier ; une ligne sous la rassurance renvoie à l'étape Livraison, tant que l'option est proposée (`Checkout/ViewModel/Cart/GiftWrapNote.php`, `php-cart/gift-wrap-note.phtml`, §32) |
| **Mention sous le total** | Admin › *Configuration › Madame Aiguille › Catalogue › Mention sous le prix* | Même réglage que la fiche produit. Vide = rien n'est affiché ; aucune mention fiscale n'est écrite dans le code |
| Nombre d'articles affichés dans le tiroir | Admin › *Stores › Configuration › Sales › Checkout › Shopping Cart Sidebar* | Valeurs natives Magento conservées |
| Textes des messages de stock et des totaux | `i18n/fr_FR.csv` du thème | Les paquets de langue Magento 2.4.9 ne contiennent plus de traductions : sans ces entrées, la boutique affiche « Shopping Cart », « SousTotal » et « The requested qty is not available » |

### Templates et ViewModels

| Fichier | Rôle |
|---|---|
| `Magento_Checkout/layout/checkout_cart_index.xml` | Injection des ViewModels, bloc de rassurance, état vide du lot 3 |
| `Magento_Checkout/templates/php-cart/wrapper.phtml` | Deux colonnes ≥ 1024 px, titre « Mon panier — N articles », barre de franco |
| `…/php-cart/form.phtml` | Intitulés de colonnes, liste des lignes, actions, composant Alpine du sélecteur de quantité |
| `…/php-cart/item/default.phtml` | Ligne produit : image 4:5, variante, rareté, quantité plafonnée, sous-total |
| `…/php-cart/item/renderer/actions/{edit,remove}.phtml` | Modifier / Retirer, cibles de 44 px |
| `…/php-cart/totals.phtml` | Classes des totaux ; segments et ordre restent natifs |
| `…/php-cart/{methods,onepage-link}.phtml` | Bouton « Passer commande » et rassurance |
| `…/php-cart/shipping.phtml` | Estimation de livraison — script du parent conservé tel quel |
| `MadameAiguille_Theme/templates/cart/coupon.phtml` | Code promo, masqué selon la configuration |
| `Magento_Theme/templates/html/cart/cart-drawer.phtml` | Mini-panier en tiroir |
| `ViewModel/Cart/FreeShipping.php` | Seuil, montant restant, progression, libellés |
| `ViewModel/Cart/Stock.php` | Plafond de quantité d'une ligne, disponibilité, mentions de rareté |
| `ViewModel/Cart/Summary.php` | Nombre d'articles et sous-total pour l'en-tête |
| `ViewModel/Cart/Options.php` | Visibilité du code promo |
| `Plugin/Checkout/CustomerData/AddCartData.php` | Ajoute à la section privée `cart` le plafond de stock de chaque ligne et l'état du franco |
| `web/tailwind/theme/page-cart.css` | Tous les styles du panier et du tiroir |

**Quantité plafonnée au stock.** Le renderer natif borne la quantité sur `max_sale_qty` (10 000 par défaut) : une cliente pouvait saisir six exemplaires d'une série où il en restait trois et ne l'apprendre qu'en validant. `Cart\Stock` ramène le plafond au stock vendable, via `LimitedSeries` — seule autorité du projet sur le stock. Sur un configurable, c'est le stock de l'enfant réellement commandé, pas la somme des tailles. Alpine ne fait que borner l'interface : toute quantité reste validée par Magento.

**Franco de port.** Le montant restant est calculé côté serveur, à partir du quote sur la page panier et de la section privée dans le tiroir — jamais depuis un prix lu dans le DOM. La barre annonce un montant, jamais un pourcentage : « 12,00 € » est actionnable, « 75 % » ne l'est pas. Une fois le seuil franchi, elle passe en succès et se tait.

**Mini-panier.** Tiroir de 380 px sur desktop, plein écran sous 768 px. Au-delà de quatre articles la liste défile, le pied reste visible. Le compteur affiche le nombre d'exemplaires, comme le badge du header et le titre de la page panier. Deux écarts nécessaires avec le gabarit du parent, commentés dans le template : le glissement est animé en CSS et non par les attributs `x-transition` (sur un `<dialog>` piloté par `x-htmldialog`, ils retardent l'ouverture de plusieurs secondes et empêchent la fermeture) ; et l'état ouvert force l'affichage en colonne, `x-show` écrivant un `display` inline qui casserait la liste défilante et le pied fixe.

### Estimation des frais de port

Le calcul est **entièrement natif** : appels REST `estimate-shipping-methods` et `totals-information`, mémorisation de l'adresse dans customer-data. Seul le gabarit change.

**Seules les méthodes réellement retournées par Magento sont affichées**, groupées par transporteur. Depuis le lot 5 : Mondial Relay (grille au poids, 0 € au-delà du franco) et, en France, le retrait à l'atelier à 0 €. Aucun nom de transporteur ni aucun tarif n'est écrit en dur. Quand aucune méthode n'est retournée, un message le dit au lieu de laisser la zone vide.

### Recette du 10/09/2026

- Panier vide, une création simple, un configurable (variante et stock de l'enfant), plusieurs lignes, quantité maximale, suppression du dernier article, rafraîchissement de page.
- Mini-panier à 1440 et 390 px : ouverture, fermeture au bouton, à la touche Échap et au clic extérieur, retour du focus au bouton panier, liste défilante à six lignes, quantité jusqu'au plafond, suppression, compteur synchronisé avec la page panier.
- Estimateur avec et sans code postal : France 75011 renvoie la méthode active et met à jour le total ; destination non desservie affiche le message dédié.
- **Concurrence** : stock ramené à 1 sur une ligne qui en contenait 3 → bandeau « Une création de votre panier vient d'être épuisée », message sur la ligne, photo grisée, plafond atteint, et **retour au panier au lieu du tunnel de commande**. Stock restauré ensuite.
- **Produit désactivé pendant que le panier est ouvert** : Magento retire la ligne **sans aucun message**. Comportement natif, conservé faute de pouvoir l'améliorer sans ajouter de logique métier — à trancher avec Pierre (voir §23).
- Accès au checkout, et absence de RequireJS/Knockout sur le panier comme sur le tiroir.
- Tests unitaires du module : **24 tests, 64 assertions**.

## 21. Compte client et commandes (lot 7)

Les pages du compte restent en **Hyvä** — seul le checkout bascule sur le thème Luma du fallback. Tout ce que Magento fournit nativement est conservé : formulaires, validation, pagination, carnet d'adresses, sections privées. Le lot n'ajoute que des gabarits de rendu et des ViewModels.

### Où se trouve quoi

| Écran | Layout du thème | Gabarit |
|---|---|---|
| Toutes les pages du compte | `Magento_Customer/layout/customer_account.xml` | ajoute la classe `madameaiguille-account`, injecte le ViewModel d'identité, retire les entrées inutiles (liste d'envies, avis, produits téléchargeables, cartes bancaires) et remonte le lien de déconnexion |
| Navigation latérale | idem | `Magento_Customer/templates/account/navigation.phtml` |
| Tableau de bord | `Magento_Sales/layout/customer_account_index.xml` | `Magento_Sales/templates/order/recent.phtml` — le bloc des dernières commandes est remonté au-dessus des informations |
| Mes commandes | `Magento_Sales/layout/sales_order_history.xml` | `Magento_Sales/templates/order/history.phtml` |
| Détail d'une commande | `Magento_Sales/layout/sales_order_view.xml` | `Magento_Sales/templates/order/view.phtml` | ; l'encart « Emballage et message cadeau » est l'enfant `madameaiguille_gift_card` (lot 11, §32), aussi sur les factures, avoirs, expéditions et impressions |
| Création de compte | — | `Magento_Customer/templates/newcustomer.phtml` |
| Réinitialisation du mot de passe | — | `Magento_Customer/templates/form/resetforgottenpassword.phtml` |
| Assistance distante | `Magento_LoginAsCustomerAssistance/layout/customer_account_{create,edit}.xml` | le bloc natif d'opt-in est retiré : il n'entre pas dans le parcours convenu. **Le retirer par un `.phtml` vide ne suffit pas** — son layout est chargé après celui du compte, il faut viser le nom du bloc |

**Adresses (lot 11)** : en France, la région est facultative et masquée ; elle est effacée à l'enregistrement d'une adresse (`Theme/Plugin/Customer/DropHiddenOptionalRegion.php`), sinon le formulaire renvoyait l'ancien nom de région dans un champ caché (§32).

Styles : `web/tailwind/theme/account-nav.css` (colonne de 280 px, accordéon sous 768 px, entrée courante en `<strong>`) et `web/tailwind/theme/page-customer.css` (cartes de commande, badges de statut, frise, états vides, formulaires).

### ViewModels

| ViewModel | Rôle |
|---|---|
| `ViewModel\Customer\AccountSummary` | Nom et adresse email de la cliente connectée, affichés en tête de la navigation |
| `ViewModel\Order\Progress` | Phrase d'avancement, variante de badge, étape courante et frise datée d'une commande |
| `ViewModel\Styleguide\OrderStates` | Uniquement pour `/styleguide` : construit des commandes d'exemple **non enregistrées** et les fait passer par `Order\Progress` |

**Aucun `switch` sur un code de statut dans un `.phtml`.** Le gabarit reçoit une phrase et un nom de variante ; toute la correspondance vit dans `Order\Progress`. Une carte de commande n'affiche donc jamais un statut sec : elle dit où en est la commande (« Je couds votre commande avec soin avant son expédition. »).

### Les six statuts

Créés par le data patch `Setup/Patch/Data/CreateOrderStatuses`, à partir de la table unique `Model/Order/StatusConfig`. Le patch écrit en `insertOnDuplicate` : rejouer `setup:upgrade` ne crée jamais de doublon, il rafraîchit le libellé.

| Libellé (cliente et back-office) | Code | État Magento |
|---|---|---|
| En attente de paiement | `madameaiguille_pending_payment` | `pending_payment` |
| Paiement reçu | `madameaiguille_payment_received` | `processing` |
| En préparation | `madameaiguille_preparing` | `processing` |
| Expédiée | `madameaiguille_shipped` | `complete` |
| Prête pour retrait | `madameaiguille_ready_for_pickup` | `processing`, et `new` depuis le 30/10/2026 (retrait payé sur place, avant facture : `Checkout/Setup/Patch/Data/AllowReadyForPickupBeforePayment.php`) |
| Livrée | `madameaiguille_delivered` | `complete` |

La frise du détail de commande a cinq étapes. Elle suit le parcours livraison par défaut et remplace « Expédiée » par « Prête pour retrait » dès qu'un passage par ce statut figure dans l'historique. Une commande **payée sur place** (méthode `cashondelivery`, retrait seulement) suit sa propre frise de quatre étapes : En attente de paiement → Prête pour retrait → Paiement reçu → Livrée (30/10/2026), pour ne jamais afficher un paiement qui n'a pas eu lieu. Les dates viennent de l'historique natif des statuts, jamais d'un champ ajouté. Les statuts natifs des commandes antérieures (`pending`, `processing`, `complete`) sont ramenés au statut équivalent pour que leur suivi reste cohérent.

### Textes français

`i18n/fr_FR.csv` du thème, 220 lignes. Les paquets de langue Magento 2.4.9 sont **vides** : sans ce dictionnaire, le compte affiche « Sign In », « Order # » ou « My Account ». Les clés sont les chaînes réellement émises par Magento — les recopier exactement, ponctuation comprise, en les relevant sur la page plutôt qu'en les devinant.

### Recette

À rejouer à **1440 et 390 px** : création de compte, connexion, déconnexion, mot de passe oublié et réinitialisation, tableau de bord, liste de commandes vide puis remplie, détail d'une commande, ajout et modification d'adresse, changement de mot de passe. Vérifier qu'aucune page du compte ne charge RequireJS ni Knockout. Les états visuels sans donnée réelle sont consultables sur `/styleguide`, section « Compte client et commandes ».

## 22. Emails transactionnels (lot 7)

**Décision** : on garde les gabarits transactionnels **natifs de Magento**, habillés par une enveloppe commune. Céline continue donc de les éditer dans *Marketing › Communications › Modèles d'e-mail*, et une montée de version de Magento ne réécrit pas des gabarits maison.

### L'enveloppe commune

`Magento_Email/email/header.html` et `Magento_Email/email/footer.html` dans le thème enfant : logo officiel, salutation de clôture, mention « Fait main en France en très petites séries », liens Contact et Mon compte. Tous les emails du site en héritent, y compris ceux que Magento envoie sans qu'on les ait touchés.

Les styles email sont en **LESS** (Magento ne compile pas Tailwind pour l'email) :

| Fichier | Rôle |
|---|---|
| `web/css/source/_email-variables.less` | Palette de marque en hexadécimal, synchronisée à la main avec `hyva.config.json` — les clients email ne comprennent pas les variables CSS |
| `web/css/source/_email-extend.less` | Habillage : en-tête, cartouche de commande, bouton, note, pied |
| `web/css/source/_typography.less` | `@font-face` des fontes de marque, avec repli Georgia / serif |
| `web/css/email.less`, `email-inline.less`, `email-fonts.less` | Points d'entrée compilés par Magento |

### Les deux notifications métier

Elles n'existent pas dans Magento : « paiement reçu » et « prête pour retrait » sont propres au parcours de l'atelier.

- Gabarits : `MadameAiguille_Theme/email/payment_received.html` et `ready_for_pickup.html`, déclarés dans `etc/email_templates.xml` sous les identifiants `sales_email_madameaiguille_payment_received_template` et `sales_email_madameaiguille_ready_for_pickup_template`.

  > **L'identifiant d'un gabarit n'est pas libre.** Dès qu'un champ de configuration utilise le modèle source `Config\Source\Email\Template`, Magento reconstruit l'identifiant à partir du **chemin du champ**, slashs remplacés par des underscores : `sales_email/madameaiguille_payment_received/template` → `sales_email_madameaiguille_payment_received_template`. Si `email_templates.xml` déclare un autre nom, la page *Emails de vente* ne s'ouvre plus du tout — `UnexpectedTemplateIdValueException: Email template is not defined`, et pas seulement sur notre groupe : la section entière tombe. Même convention que `sales_email_order_template` chez Magento.
- Déclenchement : `Observer/SendOrderStatusEmail` sur `sales_order_save_after`, **uniquement si le statut a réellement changé**, puis `Model/Order/Email/StatusEmailSender`. Aucune règle d'envoi dans un gabarit.
- Réglages : *Boutiques › Configuration › Ventes › Emails de vente*, groupes « Paiement reçu » et « Prête pour retrait » (activation, expéditeur, gabarit). Les deux sont activés par défaut sur le gabarit du module.
- L'email de retrait reprend le **commentaire de statut visible par la cliente** saisi dans la commande : c'est là que Céline écrira l'adresse, la date et l'heure de la remise en main propre.

L'accusé de réception du formulaire de contact (`MadameAiguille_Contact/email/acknowledgement.html`) a été repris pour utiliser la même enveloppe.

### Emballage et message cadeau (lot 11)

L'email de commande garde l'encart natif du message cadeau. Les emails de **facture, d'avoir et d'expédition** reçoivent l'encart « Emballage et message cadeau » (De la part de, Pour, message) sous les articles : gabarit `MadameAiguille_Checkout::email/gift-card.phtml`, enfant du bloc racine `items` de `sales_email_order_*_items`, ajouté au rendu par `Plugin/Sales/AppendGiftCardToEmail` — la directive `{{layout}}` ne rend que ce bloc racine (§32). Styles : `.madameaiguille-gift-card` dans `_email-extend.less`.

### Ce qui n'est pas bouclé

- ~~**Email de virement**~~ : sans objet depuis le call du 11/09/2026 (carte bancaire en ligne, paiement sur place au retrait). Aucun gabarit n'avait été créé.
- ~~**Modalités de retrait**~~ : depuis le lot 5, l'email « Prête pour retrait » reçoit aussi `pickup_slot`, `pickup_location_name`, `pickup_location_address` et `pickup_directions_url` (§26). Le commentaire visible reste repris en complément.
- **Mention de TVA** : en pied de tous les emails depuis le lot 5, via `{{config path="madameaiguille/legal/vat_mention"}}`.
- **Délivrabilité et SMTP** (SPF, DKIM, DMARC) : dépendent du domaine, **lot 8**. Tant que le SMTP de production n'est pas en place, un email peut partir sans arriver.
- **Recette de bout en bout** d'une commande payée en ligne : statuts câblés au lot 5 sur Mollie, rebranchés sur Stripe au lot 8 ; paiement local recetté (§26), recette serveur au §23.

## 23. Lot 8 : ce qui reste à faire

Le lot 8a (infrastructure) est livré depuis le 10/10/2026 ; le **lot 8**, dernier lot, est **clos le 02/11/2026** : il n'y a plus de lot, la suite se lit dans `docs/guide-exploitation.md`. La boutique tourne sur `https://madame-aiguille.fr`, installation neuve, mode production, paiement Stripe en live, **indexée depuis l'ouverture du 02/11/2026**, administration réservée (§29). La recette de production, la qualité (page « Lighthouse » du site de documentation) et le back-office de Céline sont faits. Le tableau garde l'historique de chaque sujet : « Soldé » quand il n'y a plus rien à faire, sinon l'action attendue et son responsable.

| Sujet | Action attendue | Responsable / échéance |
|---|---|---|
| **Clés reCAPTCHA v2 invisible** | Créer les clés pour `madame-aiguille.fr` dans la console Google, les saisir dans *Sécurité › Google reCAPTCHA Storefront* ; **ensuite seulement** activer le type sur création de compte, contact, newsletter et mot de passe oublié (sans clés, ces formulaires refuseraient tout envoi). Recetter refus serveur et envoi normal. **Constat du 23/10/2026** : clés saisies et quatre types actifs sur le serveur (`env:check`) ; reste la recette. | Pierre (clés), lot 8 (activation, recette) |
| **Catalogue réel** | Catégories et 2 à 3 premières créations saisies avec Céline dans l'administration (set « Création », poids obligatoire, photos 4:5), puis `madameaiguille:catalog:check-weight` | Pierre et Céline, avant l'activation Stripe en live |
| **Recette de production** | Sur le vrai site et un catalogue réel, **Stripe en mode test** : relais + cadeau + CGV → « Paiement reçu », facture, webhooks reçus (endpoint créé automatiquement) ; carte refusée et 3-D Secure (cartes de test Stripe) ; Apple Pay / Google Pay une fois le domaine déclaré ; retrait payé sur place ; **facture et avoir avec emballage** sur une commande dédiée, remboursement en ligne déclenché par Pierre ; emails **reçus** (confirmation, paiement reçu, prêt pour retrait, expédition, création de compte, contact avec JPG / PNG) ; newsletter invitée et connectée avec clic de confirmation, aucune inscription sans la case ; écrans du tunnel, des confirmations et du compte à 1440 / 390 px. Commandes de test annulées dans l'administration. Paiement local déjà recetté (§26) | Pierre et agent, lot 8 |
| **Activation du compte Stripe** | Compléter l'activation du compte (identité, IBAN) dans le tableau de bord ; activer carte, Apple Pay, Google Pay (Link à trancher) ; déclarer `madame-aiguille.fr` dans les domaines de paiement (Apple Pay) ; puis **un paiement réel** par Pierre en mode live (petit montant, remboursé) et décider du mode jusqu'à l'ouverture. La commande Mollie de 2 € du serveur se solde par un **avoir hors ligne** (pas de suppression : numérotation des factures) | Pierre, après la recette en mode test |
| **Alerte Google Safe Browsing** | Le formulaire de connexion de l'administration, analysé par deux robots Google le 10/10/2026 avant sa fermeture, a fait classer `madame-aiguille.fr` en « pages trompeuses » (Search Console, 11/10/2026 ; `www` reste sain). Administration fermée au public (401 par toutes ses entrées), réexamen demandé dans Search Console. Vérifier la levée ; surveiller *Problèmes de sécurité* | Pierre, sous quelques jours ; **à lever avant l'activation Stripe en live** |
| **IP de Céline** | L'ajouter à la liste de l'administration (`deploy/serveur/90-acces-admin.sh <ip-pierre> <ip-céline>`) ; en attendant, identifiant et mot de passe HTTP | Pierre, quand elle sera connue |
| **Sauvegardes** | Aucune sauvegarde automatique de la base et des médias, hormis le dump pris par chaque bascule qui modifie la base. Planifier dump quotidien + médias, rétention, copie hors du VPS, **test de restauration** | Lot 8, **avant la première vraie commande** |
| **Tarifs Mondial Relay** | **Grille définitive posée le 02/11/2026** (`Theme/data/tablerates-mondial-relay.csv`) : France et Monaco = tarif pro « 0-9 colis/mois » ×1,2 (Céline, en franchise, paie la TVA sans la récupérer) ; Belgique et Luxembourg = prix publics TTC Mondial Relay du 15/06/2026 (pas de tarif pro fourni), Monaco aligné sur la France. **Importée sur le serveur le 02/11/2026** (version `20261102-084408-2fc1e82`, 26 lignes, bornes vérifiées). Emballage type : **0,2 kg**, ajouté une fois par colis (`Checkout/Plugin/Shipping/AddPackagingWeight.php`, réglage *Madame Aiguille › Mondial Relay › Poids de l'emballage*) | Soldé |
| **Automatisation Mondial Relay** | Le compte pro fournit aussi une **clé privée** et un **code marque** pour l'API Web Services (appels serveur signés) : création des expéditions et étiquettes depuis Magento, numéro de suivi ajouté automatiquement à l'expédition, contrôle serveur du point choisi. Non utilisés : le widget ne demande que le code enseigne, et Céline crée ses étiquettes dans l'espace pro. La clé privée est un secret : configuration chiffrée de l'administration, jamais le dépôt | Décision après l'ouverture, selon le volume de commandes |
| **Lieu de retrait réel** | Adresse, coordonnées et, si souhaité, image de plan dans *Madame Aiguille › Retrait à l'atelier*. Un lieu générique « Saint-Épain (37800) » est en place | Céline |
| **Moyens de paiement** | **Cinq moyens retenus (décision de Pierre du 30/10/2026)** : carte bancaire, Apple Pay, Google Pay, **Bancontact** et **Klarna**, réglés dans le tableau de bord Stripe et l'administration (ne pas y toucher sans Pierre). Ils remplacent le choix du 14/10/2026 (carte, Apple Pay, Google Pay). Le retrait à l'atelier se règle en ligne ou sur place, par carte au TPE ou en espèces (décision du 30/10/2026). **CGV complétée le 30/10/2026** (`Theme/Setup/Patch/Data/ListPaymentMethodsInTerms.php`) : §5 avec les cinq moyens, Klarna présenté comme un service de Klarna selon ses propres conditions ; §4, commande en retrait payée sur place définitive dès son enregistrement. À faire valider par le conseil de Céline, comme toute la CGV | Pierre / Céline |
| **Contenus juridiques** | Brouillons en place sur le serveur. Compléter : hébergeur (OVH), médiateur de la consommation, date de mise en ligne, délai de réponse ; citer **Brevo** (emails), **Google reCAPTCHA**, **Mondial Relay**, **OpenStreetMap** et **Stripe** dans la confidentialité — Stripe peut transférer des données hors de l'UE : à faire mentionner par le conseil ; ~~ajouter l'emballage cadeau à la CGV~~ (fait au lot 11 : `DescribeGiftOptionInTerms`) ; retirer les encadrés « Brouillon ». Le nom du prestataire (Mollie → Stripe) est corrigé par `NameStripeInLegalPages`, le retrait payable en ligne ou sur place par `OfferOnlinePaymentForPickupInLegalPages`, les cinq moyens de paiement par `ListPaymentMethodsInTerms`. La confidentialité cite **Klarna** depuis le 30/10/2026 (`NameKlarnaInPrivacyPage` : données transmises quand la cliente le choisit, traitées pour son propre service) ; texte à valider par le conseil | Céline avec conseil, avant l'activation Stripe en live |
| **Contenus génériques** | Remplacer `home_story`, `home_actualities`, `a-propos`, `nos-tissus`, `contact_help`, `contact_locations` ; choisir la destination du CTA « Voir toutes les nouveautés » | Céline, avant l'activation Stripe en live |
| **Téléphone de la boutique** | *Général › Informations sur le magasin* (non versionné, dépôt public) | Pierre / Céline |
| **Langue de l'administration** | Passer chaque compte en *Français (France)* dans *Paramètres du compte* (réglage par utilisateur, §28) | Pierre ; Céline à la création de son compte |
| **Compte et rôle de Céline** | Rôle **« Atelier »** créé par `Theme/Setup/Patch/Data/CreateWorkshopRole.php` (02/11/2026) : ventes, catalogue (sans design), clientes (sans suppression, mot de passe, groupes ni connexion à leur place ; la fiche reste modifiable, Magento n'ayant pas de lecture seule), pages (sans suppression ni design), blocs, médiathèque, code promo, modèles d'emails, abonnés, stock bas, section *Madame Aiguille*, case des CGV, *Mon compte*, et **sa double authentification** (`Magento_TwoFactorAuth::tfa`, ajouté par `AllowWorkshopTwoFactorAuth` : sans ce droit, la connexion d'un rôle restreint est refusée à l'étape du code). Reste : **compte à son nom** créé par Pierre (`admin:user:create`, puis rôle « Atelier » dans *Système › Permissions › Tous les utilisateurs*, langue *Français (France)*), double authentification à l'enrôlement. **Compte créé par Pierre le 02/11/2026.** Guide illustré livré : `docs/guide-back-office.md` (captures prises avec un compte de test « Atelier » local). Restes : l'entrée « Braintree Virtual Terminal » des ventes (Braintree non configuré) et la section « Subscriptions by Stripe » de la fiche produit, inutiles, à masquer | Soldé (compte, guide) |
| **Ouverture des ventes** | Préparée le 02/11/2026 : `Theme/Setup/Patch/Data/OpenStoreToSearchEngines.php` (robots `INDEX,FOLLOW`, `robots.txt` sans panier, tunnel, compte, recherche ni retours Stripe ; sitemap `https://madame-aiguille.fr/media/sitemap.xml`, régénéré chaque nuit, annoncé dans `robots.txt`), `DisableNativePrivacyPage` (page anglaise native retirée), bascule et `env:check --serveur` sans `--noindex`. Après déploiement, Pierre lance `deploy/serveur/95-ouverture-ventes.sh` (retire `X-Robots-Tag`), génère le sitemap (*Marketing › Plan du site › Générer*) puis, dans la Search Console, déclare le sitemap et demande l'indexation de l'accueil | Pierre (déploiement, script, Search Console) |
| **Domaine secondaire** | `madameaiguille.fr` paraît libre (aucun serveur de noms, 02/11/2026) : conseillé (~7 €/an) contre les fautes de frappe et l'usurpation. Redirection 301 par nginx avec certificat (la redirection web d'OVH ne gère pas HTTPS) : enregistrements A vers le VPS, puis script à écrire | Pierre (achat) |
| **Délivrabilité** | Vérifié le 02/11/2026 sur Gmail et Proton : SPF, DKIM (`ovhmo-selector-1` pour Zimbra, `brevo1`/`brevo2` pour Brevo) et DMARC **passent**, alignés sur `madame-aiguille.fr`, pour Zimbra comme pour les emails transactionnels. DMARC passé en **`p=quarantine`** par Pierre le 02/11/2026 ; `p=reject` après quelques semaines de rapports propres (Brevo › DMARC) | Pierre |
| **Hygiène du serveur** | Traité au lot 8 : `<title>` de l'accueil et espace de la connexion (`67be41f`), Magento Analytics, export Commerce et Payment Services désactivés (`1d7dd31`), script de suppression du compte RabbitMQ `guest` (`8f953ab`), **joué par Pierre le 02/11/2026** (seul reste le compte `madame-aiguille`) | Soldé |
| **Session / connexion dans le tunnel** | Fusion du panier à la connexion et expiration réelle de session conservées natives, non rejouées | Recette transversale du lot 8 |
| **Dépendances distantes du widget** | Leaflet est chargé par RequireJS à la même URL non versionnée que celle du widget ; une évolution distante peut nécessiter une nouvelle recette | Pierre, à chaque mise à jour / lot 8 |
| **Widget Mondial Relay** | Les onglets Horaires / Photo de l'infobulle de la carte restent bloqués par la CSP (identifiants variables) ; la liste et la sélection fonctionnent | Limite assumée |
| **Mesure d'audience (lot 9)** | Livrée le 03/11/2026 (§30). Restent : la **base `matomo`** à inclure dans les sauvegardes à mettre en place (`guide-exploitation.md` §5) ; l'**IP de l'atelier** à exclure dans Matomo ; le texte « Mesure d'audience » de la page Confidentialité à faire valider avec le reste de la page ; relire `conformite/matomo-cnil.md` avant toute nouvelle fonction de Matomo | Pierre ; Céline avec conseil |
| **Galerie Instagram (lot 11, C1)** | **En service depuis le 09/11/2026** (§32) : jeton de la connexion unifiée et identifiant du compte saisis par Pierre, 4 publications synchronisées, `env:check --serveur` à 0 erreur (« jeton sans expiration »), accueil contrôlé à 1440 px | Soldé |
| **Option cadeau en production (lot 11, B)** | Recette complète faite en local le 08/11/2026. En production, Pierre la fait lui-même avec Stripe en **mode live** (décision du 08/11/2026) : commande réelle avec l'option, puis facture, avoir et remboursement depuis l'administration | Pierre |
| **Libellé de l'option cadeau** | « Emballage et message cadeau » et son texte **validés par Céline le 08/11/2026**. Option décrite dans l'article 4 de la CGV par `Theme/Setup/Patch/Data/DescribeGiftOptionInTerms.php` (contenu, message recopié à la main, remboursement) ; à faire valider par le conseil avec le reste de la CGV | Soldé ; Céline avec conseil (CGV) |
| **Adresses à région fausse (lot 11, A5)** | 2 adresses du carnet (clients 1 et 2) réenregistrées par Pierre le 08/11/2026, région effacée (§32) ; les 17 adresses de commandes restent dans l'historique | Soldé |
| **Assistant IA (lot 10)** | Livré le 06/11/2026 (§31). Restent : cocher la ressource *Assistant IA des fiches produits* dans le rôle « Atelier » et recetter avec le compte de Céline ; supprimer la copie de test `CT-1-1` ; réécrire les descriptions de CT-1, TC-1 et TV-1 (vidées par le patch) ; photos à recharger en JPEG (CT-1 : PNG de 2,6 Mo) ; confirmer le prix et le poids de TC-1 (99 €, 500 g) | Pierre ; Céline |
| **Colis au-delà du dernier palier** | `tablerate` n'a pas de borne haute : au-delà de 30 kg (France, Monaco) ou 25 kg (Belgique, Luxembourg), un colis prend le tarif du dernier palier alors que Mondial Relay le refuse | Limite assumée, improbable |
| **Réseau TikTok** | Saisir l'URL dans *Madame Aiguille › Réseaux sociaux* ; tant qu'elle est vide, l'icône est masquée | Céline |
| **Seuil de TVA intra-UE** | Aucune TVA facturée, Céline étant en franchise de base. **À revoir au-delà de 10 000 € de ventes à distance intra-UE sur l'année** (guichet OSS) ; la mention se change dans *Mentions légales* | Céline avec conseil |
| Alerte ciblée « Me prévenir » | Décider si une alerte de retour d'une création précise est utile. L'inscription newsletter actuelle n'est pas une alerte de stock | Décision produit ultérieure |
| **Produit désactivé pendant qu'il est au panier** | Magento retire la ligne sans message. Décider si une information explicite est souhaitée — elle demanderait un observateur dédié | Décision Pierre |
| **Code promo du panier** | Activer le champ le jour où une règle de panier existe | Céline |
| **Textes des emails transactionnels** | Relire et personnaliser les gabarits natifs (confirmation, expédition, bienvenue, réinitialisation) dans *Marketing › Modèles d'e-mail* | Céline, avant ouverture |
| Production | Contrôler la purge des pièces jointes et des badges Nouveauté sur le serveur | Lot 8 |
| **Qualité (Lighthouse du 02/11/2026)** | Accueil : performance 94 sur ordinateur, **75 sur mobile** (image principale affichée en 9,6 s : `hero.png` de 1,47 Mo) ; catégorie 99 à 100, fiche 98 à 100 ; accessibilité, bonnes pratiques et SEO à 100, sauf **SEO 92 sur la catégorie** (pas de méta-description). Images de l'accueil et de « Nos tissus » passées en **WebP** (3,6 Mo → 129 Ko, `UseWebpHomeImages`), logo en WebP (94 → 10 Ko). Logo vectoriel et favicon « aiguille et fil » définitifs posés (02/11/2026). **Méta-description des catégories** : toutes vides ; à défaut, `Theme/Plugin/Catalog/CategoryMetaDescriptionFallback.php` reprend la description de la catégorie (160 caractères) ou compose « {Nom} : créations en tissu cousues main à Saint-Épain, en séries limitées de 5 à 10 pièces. » Une méta-description saisie dans *Catalogue › Catégories › Optimisation pour les moteurs de recherche* reste prioritaire. **Après déploiement : accueil mobile 99 (LCP 1,8 s), ordinateur 100, catégorie 100 et SEO 100, fiche 99** (`docs/recettes/lot-8.md`) | Soldé ; Céline peut affiner les méta-descriptions des catégories et des fiches |

Soldé au lot 8 : **ouverture des ventes** (02/11/2026, §29), **grille Mondial Relay définitive** et emballage de 0,2 kg (§26), **rôle « Atelier », compte et guide de Céline**, alerte de stock bas, retrait payable en ligne ou sur place, CGV et confidentialité à jour des cinq moyens de paiement, compte RabbitMQ `guest` supprimé ; **Mollie remplacé par Stripe** (23/10/2026, §26 « Paiement en ligne : Stripe »), recetté en local ; code enseigne Mondial Relay du compte pro, saisi le 23/10/2026 en local et sur le serveur ; `env:check` le contrôle, la carte ne montre plus l'avertissement de démonstration et la sélection d'un point fonctionne.

Soldé au lot 8a : domaine, DNS, HTTPS (certificat `madame-aiguille.fr` + `www`), serveur aligné (Ubuntu 26.04, PHP 8.5.4, MariaDB 12.3.3, OpenSearch 3.9, Valkey 9.0.4, Varnish 7.7), SMTP Brevo opérationnel, webhook Mollie actif et joignable, clés Mollie saisies, double authentification, langue reproductible (paquet dans `composer.lock`), fontes provisionnées par le build, déploiement versionné et retour arrière, contrôle d'environnement. Détail : §29 et `docs/recettes/lot-8a.md`. Le prompt du lot suivant est `docs/prompts/prompt-lot8.md`.

## 24. Mémo Céline — tout ce qui se règle depuis le back-office

Récapitulatif de ce qui se modifie sans toucher au code, écran par écran. Chaque ligne renvoie à la section détaillée. **Après avoir modifié un bloc ou une page CMS, vider le cache** : *Système › Gestion du cache › Actualiser le cache invalidé*.

### Contenus éditables — *Contenu › Éléments › Blocs et Pages*

| Identifiant du bloc / page | Ce qu'il pilote | Détail |
|---|---|---|
| `header_announcement` | Bandeau en haut de toutes les pages. Le vider ou le désactiver masque le bandeau | §5 |
| `home_hero`, `home_story`, `home_actualities` | Accueil : image et accroche, histoire de l'atelier, titre et introduction des nouvelles de l'atelier (les rendez-vous se saisissent dans *Configuration › Madame Aiguille › Nouvelles de l'atelier*) | §7, §32 |
| `product_reassurance` | Quatre arguments sous le bouton d'achat de la fiche produit | §10 |
| `cart_reassurance` | Deux lignes sous « Passer commande » dans le panier | §20 |
| `contact_help`, `contact_locations` | Encarts de la page Contact | §18 |
| Pages `a-propos`, `nos-tissus` | Pages éditoriales | §7 |
| Pages `cgv`, `mentions-legales`, `livraison-retours`, `confidentialite` | **Pages juridiques, pré-remplies d'un brouillon.** Chacune commence par un encadré « Brouillon à faire relire » : le retirer une fois le texte validé. Les éléments **entre crochets** sont à compléter (e-mail de contact, hébergeur, médiateur de la consommation, date) | §7 |

### Réglages — *Boutiques › Configuration › Général › Madame Aiguille*

| Réglage | Effet | Détail |
|---|---|---|
| Réseaux sociaux | Liens affichés dans le pied de page : Instagram, Facebook, TikTok. Un champ vide masque le réseau | §6 |
| Mentions légales › Mention de TVA | Imprimée sur les factures PDF et en pied de tous les e-mails. « TVA non applicable, art. 293 B du CGI. » tant que la franchise s'applique | §26 |
| Mondial Relay › Code enseigne | Code du compte pro (Offre Start). « BDTEST » = démonstration, la carte l'affiche | §26 |
| Mondial Relay › Poids de l'emballage | 0,2 kg, ajouté une fois par colis au poids des créations pour choisir le tarif. À ajuster si l'emballage change | §26 |
| Retrait à l'atelier | Nom, adresse et indications du lieu ; latitude / longitude (lien « Itinéraire ») ; image de plan facultative ; **disponibilités de chaque semaine** (jour, de, à — plusieurs plages possibles) ; durée d'un créneau ; clientes par créneau ; délai minimum avant un retrait ; nombre de jours proposés ; **jours sans retrait** (une date `AAAA-MM-JJ` par ligne, ou une période `AAAA-MM-JJ/AAAA-MM-JJ`) | §26 |
| Emballage cadeau | Proposer ou non l'option « Emballage et message cadeau », son **prix**, son libellé, le texte affiché sous la case et la **longueur maximale du message** (250 caractères) | §26, §32 |
| Nouvelles de l'atelier (accueil) | Une ligne par rendez-vous : date, jusqu'au (plusieurs jours), titre, lieu, texte. Affichés sur l'accueil du plus proche au plus lointain (quatre au plus), masqués le lendemain de leur fin. Visible dès l'enregistrement : le message « types de cache invalides » qui suit peut être ignoré pour ce réglage | §32 |
| Catalogue › Seuil de rareté | À partir de combien d'exemplaires restants la mention « Plus que N exemplaires » s'affiche. `0` désactive | §8 |
| Catalogue › Mention sous le prix | Petite ligne sous le prix en fiche produit **et** sous le total du panier. Vide = rien | §8, §20 |
| Panier › Seuil de livraison offerte | Montant à partir duquel le point relais est offert (**60 €**), et montant de la barre du panier. `0` supprime le franco et la barre. Penser au bandeau et au bloc `product_reassurance`, qui citent « 60 € » en toutes lettres | §20, §26 |
| Panier › Afficher le champ code promo | Masqué tant qu'aucun code n'existe | §20 |
| Formulaire de contact › Conservation des pièces jointes | Durée avant suppression automatique des photos reçues (30 jours par défaut) | §18 |

### Statistiques — *Rapports › Statistiques du site* (lot 9)

| Geste | Effet | Détail |
|---|---|---|
| **Consulter les statistiques** | Ouvre Matomo (`https://stats.madame-aiguille.fr`) : visites, pages, sources, appareils, pays, recherche interne, pages introuvables. Connexion avec **son compte Matomo** (lecture seule), distinct de celui de Magento. Un rapport mensuel arrive sur `contact@madame-aiguille.fr`. Guide : `guide-back-office.md` §7 | §30 |
| *Configuration › Général › Mesure d'audience* | Activation, adresse de Matomo, identifiant du site : **réservé à Pierre** (hors du rôle « Atelier »). « Non » coupe la mesure, la boutique fonctionne à l'identique ; vider le cache après un changement | §30 |
| Page `confidentialite`, sous-section « Mesure d'audience » | Décrit Matomo et contient le module d'opposition (`{{block class="MadameAiguille\Analytics\Block\OptOut" …}}`) : **ne pas supprimer cette ligne** en retouchant la page | §30 |

### Rédiger une fiche avec l'assistant IA — fiche produit, section *Contenu* (lot 10)

| Geste | Effet | Détail |
|---|---|---|
| **Rédiger avec l'IA** | Panneau au-dessus de la description : *Analyser la fiche* (questions), répondre, *Rédiger les textes*, cocher, *Insérer dans la fiche*, puis **relire et Enregistrer**. Pas à pas illustré : `guide-back-office.md` §8 | §31 |
| Points à confirmer | Encadré jaune de l'aperçu : ce que l'assistant n'a pas pu vérifier. **À régler avant d'enregistrer** (corriger le texte ou répondre et régénérer) | §31 |
| Retoucher | *Plus court*, *Plus chaleureux*, *Régénérer*, ou une consigne libre ; chaque retouche compte comme une demande | §31 |
| Plafond | 50 demandes par jour pour toute la boutique (analyses, rédactions et retouches) ; au-delà, l'assistant reprend le lendemain | §31 |
| *Configuration › Général › Assistant IA* | Activation, clé, plafond : **réservé à Pierre** (hors du rôle « Atelier »). « Non » fait disparaître le bouton, la boutique fonctionne à l'identique | §31 |
| Description | Éditeur classique (Page Builder retiré le 06/11/2026) : le texte se relit tel qu'il sera affiché | §31 |

### Livraison — *Boutiques › Configuration › Ventes › Méthodes de livraison*

| Réglage | Effet | Détail |
|---|---|---|
| Retrait à l'atelier (Madame Aiguille) | Activer ou couper le retrait ; libellés ; **pays où il est proposé** (France par défaut) | §26 |
| Mondial Relay (*Table Rates*) | Activation et libellés. **Les tarifs ne se saisissent pas ici** : envoyer la grille à Pierre, qui met à jour le fichier versionné et le réimporte | §26 |

### Tunnel, CGV et newsletter — lot 6b

| Quoi | Où / effet | Détail |
|---|---|---|
| Texte des CGV | *Contenu › Pages › cgv*. Le lien du tunnel ouvre cette page ; la case d’acceptation ne remplace pas sa relecture juridique | §7, §27 |
| Case obligatoire des CGV | *Magasins › Paramètres › Conditions générales de ventes*. Accord « Conditions générales de vente », actif, application **manuelle**, toutes les vues. Modifier son texte ici ; conserver son activation et le mode manuel | §27 |
| Activation des accords | *Magasins › Configuration › Ventes › Commander › Options de commande › Activer les conditions générales* = Oui | §27 |
| Téléphone obligatoire | *Magasins › Configuration › Clients › Configuration client › Options de nom et d’adresse › Afficher le téléphone* = Obligatoire | §27 |
| Newsletter | *Magasins › Configuration › Clients › Newsletter* : activation, inscriptions invitées, email de confirmation et expéditeur. Garder **la confirmation** activée. La case du tunnel reste facultative et décochée | §27 |
| Abonnés | *Marketing › Communications › Abonnés à la newsletter*. Ne pas confondre inscription non confirmée et abonnement actif ; aucune inscription n’est faite si la case est laissée vide | §27 |
| Lieu de la confirmation de retrait | Les mêmes réglages *Madame Aiguille › Retrait à l’atelier* alimentent le tunnel, les emails et la page de succès | §26, §27 |
| Protection de création de compte | *Magasins › Configuration › Sécurité › Google reCAPTCHA Storefront*. Pierre configure les clés et le domaine ; le formulaire natif est conservé | §27 |

### Se connecter à l'administration et réglages du site en ligne — lot 8a

| Quoi | Où / effet | Détail |
|---|---|---|
| Ouvrir l'administration | Adresse privée transmise par Pierre (à garder dans un gestionnaire de mots de passe). Depuis une IP enregistrée, la page s'ouvre ; ailleurs (smartphone, déplacement), le navigateur demande d'abord un identifiant et un mot de passe communs, transmis par Pierre, puis Magento demande votre compte | §29, `deploy/serveur/README.md` |
| Double authentification | À la première connexion, Magento envoie un lien par email pour associer **Google Authenticator** ; ensuite, un code à six chiffres à chaque connexion. Téléphone perdu : demander à Pierre de réinitialiser | §29 |
| Envoi des emails | *Magasins › Configuration › Avancé › Système › Paramètres d'envoi des e-mails* : SMTP Brevo, **ne pas modifier** sans Pierre (un mauvais réglage coupe tous les emails de commande) | §29 |
| Paiement en ligne Stripe | *Magasins › Configuration › Ventes › Moyens de paiement › Stripe* : mode test / live et clés (Pierre). Les moyens proposés (carte, Apple Pay, Google Pay, Bancontact, Klarna) se règlent dans le **tableau de bord Stripe**, les remboursements se font par un **avoir en ligne** depuis la facture | §26 |
| Clés reCAPTCHA | *Magasins › Configuration › Sécurité › Google reCAPTCHA Storefront* : les clés d'abord, le type par formulaire ensuite | §23, §27 |
| Téléphone et adresse de la boutique | *Magasins › Configuration › Général › Général › Informations sur le magasin* | §29 |
| Ouverture des ventes | Boutique indexée depuis le lot 8. Ne pas repasser *robots* en `NOINDEX` dans *Contenu › Configuration du design* | §23 |

### Emails — *Boutiques › Configuration › Ventes › Emails de vente*

| Réglage | Effet | Détail |
|---|---|---|
| Paiement reçu › Activé / Expéditeur / Gabarit | Notification envoyée automatiquement quand une commande passe au statut « Paiement reçu » | §22 |
| Prête pour retrait › Activé / Expéditeur / Gabarit | Notification envoyée quand une commande passe au statut « Prête pour retrait ». Elle contient automatiquement **le rendez-vous choisi, le lieu, le lien d'itinéraire et le mode de règlement** (sur place, ou déjà réglée en ligne) ; un commentaire visible saisi dans la commande s'y ajoute | §22, §26 |
| Confirmation, expédition, avoir… | Réglages natifs de Magento, inchangés | §22 |

Les **textes** des emails se modifient dans *Marketing › Communications › Modèles d'e-mail* : dupliquer le gabarit voulu, le modifier, puis le sélectionner dans le réglage correspondant. L'en-tête au logo et le pied de page de la marque s'appliquent automatiquement — inutile de les recopier dans chaque gabarit.

### Commandes — *Ventes › Commandes*

| Quoi | Où | Détail |
|---|---|---|
| Faire avancer une commande | Ouvrir la commande, puis **Notes pour cette commande** (en bas) : choisir le statut, puis **Mettre à jour** | §21 |
| Les six statuts | *En attente de paiement*, *Paiement reçu*, *En préparation*, *Expédiée*, *Prête pour retrait*, *Livrée*. La cliente voit le même libellé, accompagné d'une phrase qui explique où en est sa commande | §21 |
| Prévenir la cliente | Cocher **Avertir le client par email** et **Visible dans le magasin** avant d'enregistrer un commentaire. Pour un retrait, y écrire les modalités : elles partent dans l'email | §21, §22 |
| Renommer un statut | *Ventes › Statuts de commande* : le libellé change côté cliente **et** côté back-office. Ne pas supprimer un statut ni changer son code | §21 |
| **Expédier en point relais** | L'*Adresse de livraison* de la commande est celle du point (« NOM — Point relais FR-087807 »). Créer l'étiquette sur l'espace pro Mondial Relay avec cette adresse, puis cliquer **Expédier** dans la commande, ajouter le numéro de suivi et **cocher « Envoyer une copie de la livraison par mail »** (sans elle, aucun email d'expédition) avant **Valider l'expédition** : la commande passe en « Expédiée » | §26 |
| **Préparer un retrait** | Le rendez-vous figure dans *Mode de livraison et paiement › Informations de livraison* (« Retrait à l'atelier — jeudi 15 octobre 2026 à 9 h 00 »). Quand la commande est prête : statut **Prête pour retrait**, l'email part avec le rendez-vous et le lieu | §26 |
| **Remettre un retrait** | La méthode de paiement de la commande dit si elle est déjà réglée. **Carte bancaire en ligne** : déjà payée et facturée, **Expédier** suffit. **Paiement sur place** : au rendez-vous, encaisser (TPE ou espèces), puis **Facturer** et **Expédier**. Dans les deux cas, la commande passe en « Livrée » | §26 |
| **Rendez-vous non honoré** | Annuler la commande (*Annuler* en haut de la commande) : le stock des créations et le créneau sont libérés automatiquement. Prévenir la cliente si besoin par un commentaire visible | §26 |
| Emballage et message cadeau | Ligne « Emballage et message cadeau » dans les totaux ; la carte à écrire (De la part de, Pour, message) est dans le *Message cadeau* de la commande, et dans l'encart « Emballage et message cadeau » de la facture, de l'expédition, de l'avoir et de leurs PDF — le **bon de livraison** l'imprime pour la préparation du colis | §26, §32 |

### Catalogue — *Catalogue › Produits* et *Catalogue › Catégories*

| Quoi | Où | Détail |
|---|---|---|
| Créer une création | *Produits › Ajouter un produit*, puis **Jeu d'attributs « Création »** en haut du formulaire. Pas à pas illustré : `docs/guide-back-office.md` | §8 |
| Photos | Ratio **4:5** (portrait), trois vues minimum, **en JPEG ou WebP** (un PNG pèse dix fois plus et ralentit la fiche ; un WebP est converti en JPEG à l'envoi). Une photo hors ratio est rognée, pas déformée | §8, §10, §31 |
| Poids | **Obligatoire**, en kilogrammes — il servira au calcul des frais de port | §8 |
| Stock | Le nombre saisi est le nombre de pièces restantes. À 0, la création passe « Épuisé » et reste visible en fin de liste | §8 |
| Stock bas | *Rapports › Produits › Stock faible* liste les créations **sous 2 pièces** (seuil posé par `Theme/Setup/Patch/Data/SetLowStockThreshold.php`) : la dernière pièce d'une série y apparaît. Aucun email : Magento Open Source n'en envoie pas pour le stock bas. Seuil réglable par création (*Quantité de notification* de la source) | §8 |
| Série limitée | Cocher *Série limitée* et renseigner le nombre de pièces | §8 |
| Modèle en deux tailles | Produit **configurable** sur l'attribut Taille ; chaque taille a son propre stock et son propre poids | §8 |
| Badge « Nouveauté » | Dates *Définir le produit comme nouveau à partir de / jusqu'au*. Ces dates alimentent aussi le bloc Nouveautés de l'accueil et les suggestions du panier vide | §8, §19 |
| Suggestions « Vous aimerez aussi » | Onglet *Produits liés*, section **Produits liés** | §10 |
| Ordre du menu et des catégories | *Catégories*, par glisser-déposer ; case « Inclure dans le menu » | §5 |

### Langue

| Quoi | Où | Détail |
|---|---|---|
| Mettre l'administration en français | En haut à droite : *nom du compte › Paramètres du compte › Langue de l'interface* → *Français (France)*, puis enregistrer avec son mot de passe | §28 |
| Corriger un texte du site | Demander à Pierre : les traductions vivent dans les dictionnaires du thème | §28 |

### Ce qu'il ne faut pas faire

- **Ne pas enregistrer un texte de l'assistant sans l'avoir relu** ni avec des points à confirmer en suspens : il peut se tromper sur une matière, une dimension ou un entretien.
- **Ne pas désactiver la double authentification** ni partager l'identifiant et le mot de passe HTTP en dehors de Pierre et Céline.
- **Ne pas changer le mode ou les clés Stripe**, ni réactiver les boutons express, sans Pierre : les boutons express contourneraient le point relais et le créneau de retrait.

- **Ne pas décocher « Gérer le stock »** sur une création : les badges et le plafond de quantité du panier en dépendent.
- **Ne pas supprimer une catégorie contenant des produits** sans les avoir déplacés d'abord.
- **Ne pas annoncer un délai ou un tarif** dans un bloc CMS tant qu'il n'est pas confirmé : les textes actuels sont des exemples à remplacer.
- **Ne pas réactiver** les transporteurs *Flat Rate* et *Free Shipping* : le franco est porté par le point relais, une méthode « Livraison gratuite » séparée n'aurait pas de point relais.
- **Ne pas importer une grille de tarifs depuis l'administration** : elle serait écrasée au prochain import du fichier versionné. Passer par Pierre.

## 25. Rituel de fin de lot

**Un lot n'est pas fini quand le code marche : il est fini quand il est recetté, documenté, fusionné et que le lot suivant est prêt à démarrer.** Cette liste est à dérouler intégralement, sans qu'on ait à la redemander. Si un point ne peut pas être tenu, on le dit et on le consigne comme limite — on ne le saute pas en silence.

### 1. Recette

- Contrôle visuel à **1440 et 390 px** sur chaque écran livré.
- Contrôle **dans l'administration** de chaque écran touché par le lot : une section de configuration qui ne s'ouvre plus ne se voit ni dans les tests, ni en façade (cf. §22, l'identifiant de gabarit d'email).
- Tests unitaires du module et `phpcs --standard=Magento2` sur les fichiers touchés.
- Vérifier que la feuille servie au navigateur est bien la dernière compilée (§2, taille du fichier).

### 2. Documentation

- Une **section par écran ou par mécanisme livré** dans ce document, avec les chemins réels.
- **§24 Mémo Céline** : tout ce que le lot rend réglable sans code — un lot qui ajoute un réglage et ne l'y inscrit pas est un réglage qu'elle ne trouvera jamais.
- **§23** : ce qui n'a pas pu être bouclé, avec son responsable et son échéance.
- **§17 Journal des livraisons** : une ligne par étape, avec les commits.
- **Pièges rencontrés** : consignés là où on les cherchera, pas dans un commit.
- `plan-de-developpement.md` : note de version, état après le lot, incertitudes levées, titre du lot marqué livré.
- `/styleguide` : les états visuels du lot, produits par les **vrais** ViewModels quand c'est possible.

### 3. Fusion et publication

- Vérifier `git status` propre et l'arbre à jour.
- Fusionner dans `main` — l'historique du dépôt est **linéaire**, on fusionne en avance rapide.
- Pousser `main` et la branche du lot sur GitHub.

### 4. Passer la main

- Écrire le **prompt de reprise du lot suivant** dans `docs/prompts/`, sur le modèle de `prompt-lot5.md` : état de départ vérifiable, ce qui est déjà tranché, règles non négociables, périmètre, ce qui ne pourra pas être bouclé, décisions à demander à Pierre, pièges connus du projet.
- Mettre à jour le prompt avec les pièges découverts pendant le lot qu'on vient de finir.
- **Après le lot 8**, il n'y a plus de prompt de lot : on met à jour `docs/guide-exploitation.md` (versions, échéances, pièges, sujets ouverts). C'est aussi la règle pour un lot ouvert ensuite, comme le lot 9 (mesure d'audience) ou le lot 10 (assistant IA des fiches produits).

## 26. Livraison et paiements (lot 5)

Lot livré le 09/10/2026 sur `codex/lot-5-livraison-paiements`, **hors 8a** (mise en ligne anticipée), différé par Pierre faute d'accès au domaine et au serveur. Périmètre arrêté par le call Céline du 11/09/2026 et les arbitrages de Pierre du 09/10/2026 (`docs/brief-call-celine-2026-09-11.md`). Spike Mondial Relay : `docs/spike-mondial-relay.md`.

### Où se trouve quoi

La logique du tunnel vit dans `MadameAiguille_Checkout`. Au lot 5, ses composants Knockout (`view/frontend/web/`) étaient livrés bruts par le module, en attendant le thème Luma enfant. Le lot 6b a créé `MadameAiguille/checkout` et y surcharge les gabarits au même chemin relatif (§27). Les originaux et leur logique métier restent dans le module ; Luma n’hérite toujours pas du thème Hyvä.

| Mécanisme | Fichiers |
|---|---|
| Socle de vente (zone, origine, TVA, chèque coupé, message cadeau) | `Theme/Setup/Patch/Data/ConfigureSalesFoundations.php` |
| Grille au poids Mondial Relay | `Theme/data/tablerates-mondial-relay.csv`, `Theme/Model/Shipping/{TableRateImporter,GridRules}.php`, `Theme/Console/Command/ImportTableRates.php`, `Theme/Setup/Patch/Data/ConfigureRelayShipping.php` |
| Franco | `Theme/Plugin/Shipping/FreeRelayAboveThreshold.php`, `Theme/Setup/Patch/Data/DisableNativeFreeShipping.php` |
| Contrôle des poids | `Theme/Model/Catalog/MissingWeightFinder.php`, `Theme/Console/Command/CheckWeight.php` |
| Point relais | `Checkout/Model/RelayPoint/*`, `Checkout/Plugin/Checkout/AssignRelayPoint.php`, `Checkout/Observer/ApplyRelayPoint.php`, `view/frontend/web/js/{view,model}/relay-point.js`, `template/relay-point.html`, `etc/csp_whitelist.xml` |
| Retrait à l'atelier et paiement sur place | `Checkout/Model/Carrier/Pickup.php`, `Checkout/Observer/RestrictPaymentToDelivery.php`, `Checkout/Setup/Patch/Data/EnablePayOnSite.php` |
| Rendez-vous de retrait | `Checkout/Model/Pickup/*`, `Checkout/Plugin/Checkout/AssignPickupSlot.php`, `Checkout/Observer/{ReservePickupSlot,AttachPickupBooking,ReleasePickupBooking}.php`, `Checkout/Block/Adminhtml/Form/Field/*`, `etc/webapi.xml`, `js/view/pickup-slot.js`, `template/pickup-slot.html` |
| Emballage cadeau | `Checkout/Model/GiftWrap/*`, `Checkout/Model/Total/{Quote,Invoice,Creditmemo}/GiftWrap.php`, `etc/sales.xml`, `etc/pdf.xml`, `Checkout/Block/Sales/GiftWrapTotal.php` (+ layouts `sales_*`), `js/view/gift-wrap.js`, `js/view/summary/gift-wrap.js` |
| Statuts sur le réel | `Checkout/Setup/Patch/Data/UseOwnStatusesAsStateDefaults.php` (lot 8, Stripe), `Checkout/Plugin/Sales/StatusOnCompletion.php` |
| Paiement en ligne Stripe (lot 8) | `Checkout/etc/config.xml` (réglages par défaut), thème `default/StripeIntegration_Payments/layout/*` (retraits Hyvä), `Theme/Setup/Patch/Data/NameStripeInLegalPages.php` — détail ci-dessous, « Paiement en ligne : Stripe »
| Report sur la commande | `Checkout/Plugin/Sales/CopyDeliveryChoicesToOrder.php` (adresse), `Checkout/Observer/CopyGiftWrapToOrder.php` (montants) |
| Validation de l'étape Livraison, envoi au serveur, récapitulatif | `js/mixin/{shipping,payload-extender,shipping-information}-mixin.js` |
| Textes alignés, mention de TVA, TikTok | `Theme/Setup/Patch/Data/{AlignDisplayWithDelivery,AlignHeaderAnnouncement}.php`, `Theme/Plugin/Sales/VatMentionOnInvoicePdf.php`, `Magento_Email/email/footer.html`, `Magento_Theme/layout/default.xml` |

### Configuration arrêtée

Posée par data patches, une seule fois : un réglage modifié ensuite dans l'admin n'est jamais réécrit.

| Chemin | Valeur |
|---|---|
| `general/country/allow` | `FR,BE,LU,MC` — la Suisse est écartée |
| `shipping/origin/*` | 35 Grande Rue, 37800 Saint-Épain, Indre-et-Loire, FR |
| `tax/defaults/country` | `FR` ; aucune règle de taxe, prix TTC = prix encaissés |
| `tax/defaults/region` | `0` (« * ») depuis le lot 11 : 219 présélectionnait l'Indre-et-Loire dans toute nouvelle adresse (§32) |
| `payment/checkmo/active` | `0` |
| `payment/stripe_payments/*` | défauts du `config.xml` du module Checkout (lot 8) : titre « Carte bancaire », formulaire intégré, encaissement immédiat |
| Statuts par défaut des états | `pending_payment` → `madameaiguille_pending_payment`, `processing` → `madameaiguille_payment_received` (lot 8) |
| `payment/cashondelivery/*` | actif, renommé « Paiement sur place (carte ou espèces) » (« Paiement sur place » jusqu'au 30/10/2026) ; proposé avec le retrait seulement |
| `carriers/tablerate/*` | actif, « Mondial Relay — Livraison en point relais », condition `package_weight` |
| `carriers/flatrate/active`, `carriers/freeshipping/active` | `0` |
| `carriers/madameaiguille_pickup/*` | actif, France seulement |
| `sales/gift_options/allow_order` | `1` — autorise le message cadeau natif, saisi **à l'étape Livraison** avec l'emballage depuis le lot 11 (§32) ; plus de bouton dans le panier |
| `madameaiguille/cart/free_shipping_threshold` | `60` (défaut du module) |

Les clés Stripe (`payment/stripe_payments_basic/*`) sont saisies dans l'admin par Pierre ; aucune n'est dans le dépôt. Mollie, utilisé jusqu'au 23/10/2026, est retiré (compte fermé).

### Grille au poids

Le CSV a le format de l'export natif de l'admin (`Country, Region/State, Zip/Postal Code, Weight (and above), Shipping Price`). **Grille définitive du 02/11/2026** : paliers « jusqu'à » 0,5 · 1 · 2 · 4 · 10 · 25 · 30 kg pour la France et Monaco (4,10 · 4,51 · 6,32 · 6,71 · 13,36 · 20,96 · 23,99 €, tarif pro HT ×1,2), 0,5 · 1 · 2 · 4 · 10 · 25 kg pour la Belgique et le Luxembourg (4,60 · 6,60 · 8,30 · 9,99 · 17,40 · 26,00 €, prix publics TTC ; « jusqu'à 3 kg » et « 4 kg » au même prix, fusionnés). Magento retient le palier dont le poids minimal est inférieur ou égal au colis : chaque palier commence donc juste au-dessus de la borne précédente (`0.5001`, `1.0001`…) pour qu'un colis de 500 g exactement reste au tarif « jusqu'à 500 g ». Le poids comparé est celui des créations **plus l'emballage type** (0,2 kg par défaut, `AddPackagingWeight`) : le transporteur natif choisit son palier sur `free_method_weight`, que le plugin augmente le temps du calcul puis remet. Exemple : 0,85 kg de créations → 1,05 kg → 6,32 €.

```bash
bin/magento madameaiguille:shipping:import-rates --dry-run   # valide sans écrire
bin/magento madameaiguille:shipping:import-rates             # remplace la grille du site « base »
```

La lecture reprend l'import natif ; en plus, chaque pays doit être un pays de vente et commencer à 0 kg. Tout se fait dans **une transaction** : un CSV invalide laisse la grille en place. Rejouable en préproduction et en production.

**Limite native** : `tablerate` n'a pas de borne haute. Un colis de plus de 5 kg prend le tarif du dernier palier.

### Franco

Une seule valeur : *Madame Aiguille › Panier › Seuil de livraison offerte*. La barre du panier et le tarif lisent la même valeur ; au-delà du seuil, le point relais passe à 0 € (sous-total avant remise, comme la barre). Le carrier natif `freeshipping`, qui affichait le franco comme une méthode à part sans point relais, est coupé.

### Point relais

Widget officiel Mondial Relay, chargé **à la demande** au premier choix du point relais : aucune requête vers Mondial Relay, unpkg ou OpenStreetMap avant. Seul le **code enseigne** est nécessaire (*Madame Aiguille › Mondial Relay*) : celui du compte pro est saisi en local et sur le serveur depuis le 23/10/2026 (configuration en base, pas dans le dépôt) ; la valeur par défaut versionnée reste `BDTEST`, qui fait afficher « compte de démonstration » à la carte ; il est complété à huit caractères par des espaces.

Pendant le tunnel, **l'adresse du panier reste celle de la cliente** : le point validé est mémorisé à côté (`quote_address.madameaiguille_relay_point_id` et `madameaiguille_relay_point`, JSON). À la validation, l'adresse du point devient l'adresse de livraison **de la commande** : société « NOM — Point relais FR-087807 », rue, code postal, ville, pays ; nom et téléphone de la cliente conservés pour l'étiquette. L'identifiant est gardé dans `sales_order_address.madameaiguille_relay_point_id`.

Contrôles serveur : point obligatoire, identifiant `XX-NNNNNN` cohérent avec le pays, pays de vente, champs non vides. Monaco cherche dans le réseau français.

### Retrait à l'atelier et rendez-vous

Transporteur `madameaiguille_pickup` à 0 €, France seulement (réglage natif *Pays*), libellé « Sur rendez-vous à l'atelier de Saint-Épain (37800) » (*Ventes › Méthodes de livraison › Retrait à l'atelier*, champ du nom de la méthode, à modifier si le lieu change). **Depuis le 30/10/2026 (décision de Pierre)**, le retrait se règle au choix **en ligne** (« Carte bancaire en ligne », Stripe) ou **sur place** (« Paiement sur place (carte ou espèces) », méthode native `cashondelivery`, carte au TPE ou espèces) ; le point relais se paie en ligne seulement. `Observer\RestrictPaymentToDelivery` ne fait plus que retirer le paiement sur place hors retrait. Les deux titres ont été renommés par `Checkout/Setup/Patch/Data/RelabelPickupPaymentChoices.php` (seulement s'ils avaient encore leur valeur d'origine).

La cliente choisit un jour puis une heure parmi les créneaux libres, lus par `GET /V1/madameaiguille/pickup-slots`. Calcul : plages hebdomadaires, durée d'un créneau, délai de prévenance, horizon, jours sans retrait (`Model\Pickup\SlotCalendar`, testé). Le créneau est revérifié au passage de l'étape Livraison, puis **réservé à la validation de la commande** : une ligne par place dans `madameaiguille_pickup_booking`, clé unique `(slot, seat)`. Deux clientes qui valident le même créneau au même instant : la seconde reçoit « Ce créneau vient d'être réservé. Revenez à l'étape Livraison pour en choisir un autre. » La place est libérée si la commande échoue, ou à l'**annulation** de la commande.

Restitution : le rendez-vous s'ajoute à la description de livraison (« Retrait à l'atelier - … — jeudi 15 octobre 2026 à 9 h 00 »), donc à l'admin, aux emails, à la facture et au compte. L'email « Prête pour retrait » reçoit le rendez-vous, le lieu, le lien d'itinéraire et `pickup_pay_on_site` (« Le règlement se fait sur place… » ou « Votre commande est déjà réglée en ligne. ») (`Model\Pickup\EmailVariables`, branché sur l'expéditeur du lot 7 par `Theme\Model\Order\Email\TemplateVariablesProviderInterface`). Le rendez-vous est formaté dans la **langue de la boutique**, pas celle de l'utilisateur de l'admin.

Lieu générique en place : « Atelier Madame Aiguille, Saint-Épain (37800) ». Pas de carte interactive : une image de plan facultative et un lien d'itinéraire Google Maps, pour un lieu unique et sans question RGPD.

### Emballage cadeau

Option « **Emballage et message cadeau** » de l'étape Livraison depuis le lot 11, 2 € par défaut (*Madame Aiguille › Emballage cadeau* : activation, prix, libellé, texte, longueur maximale du message) ; la cocher demande De la part de, Pour et le message (§32). Le *Gift Wrapping* natif est réservé à Adobe Commerce : la ligne est un total maison, porté par le panier (`quote.madameaiguille_gift_wrap`, montants sur `quote_address`), la commande, **la première facture** et **l'avoir qui solde la commande** (un retour partiel ne rembourse pas l'emballage). Affichée dans le récapitulatif du tunnel, le compte, les emails, l'admin et le PDF. Stripe ne reçoit que le montant total : aucune ligne dédiée n'est nécessaire (la ligne de surcharge Mollie a été retirée au lot 8).

Le **message cadeau** natif (la carte écrite à la main) **est** cette carte depuis le lot 11 : plus de message gratuit dans le panier, plus d'emballage sans message. Il s'affiche dans la commande, les factures, avoirs et expéditions, les emails, les PDF, le compte et l'administration (§32).

### Paiement en ligne : Stripe (lot 8)

Mollie est retiré le 23/10/2026 (compte fermé) : paquets déclarés dans le `replace` de `shop/composer.json` (ils étaient tirés par `hyva-themes/magento2-theme-module`, méthode Hyvä), Magewire et `compat-module-fallback` partis avec eux. Les commandes Mollie existantes restent lisibles grâce à la substitution native de Magento (`Payment\Model\Method\Substitution`, libellé enregistré dans la commande) : ni suppression ni module de secours.

**Module** : `stripe/module-payments` **4.7.1** et `stripe/stripe-php ~20.1.0`, depuis `repo.magento.com` (module commandé sur l'Adobe Marketplace avec le compte des clés Composer). **Pas** le méta-paquet `stripe/stripe-payments`, qui embarque Stripe Tax, inutile en franchise de TVA : la séquence de `module.xml` vers `StripeIntegration_Tax` est tolérée par Magento et le module teste `class_exists` avant usage.

| Réglage | Où | Valeur |
|---|---|---|
| Titre, flux, encaissement | `Checkout/etc/config.xml` | « Carte bancaire », formulaire intégré au tunnel (`payment_flow = 0`), `authorize_capture`, sans carte enregistrée ni reçu Stripe |
| Moyens proposés dans le formulaire | tableau de bord Stripe | carte, Apple Pay, Google Pay, Bancontact, Klarna (décision du 30/10/2026) ; Klarna et Bancontact s'affichent dans le formulaire selon le tableau de bord. Le `klarna_enabled` (0) des défauts du module Checkout ne concerne que les boutons express, inutilisés |
| Apple Pay / Google Pay | `Checkout/etc/config.xml` | interrupteur express actif, emplacement **« Checkout, within payment form »** (`checkout_page_embedded`) seul : sans lui, le module force Apple Pay, Google Pay et Link à « never » dans le formulaire. La livraison y est déjà choisie |
| Boutons express ailleurs, messages de paiement fractionné | `Checkout/etc/config.xml` + thème | coupés (fiche produit, mini-panier, panier, haut du tunnel) : ils contournent le point relais et le créneau, et leur JavaScript Luma ne tourne pas sur Hyvä |
| Abonnements, virements | `Checkout/etc/config.xml` | coupés |
| Clés et mode | *Ventes › Moyens de paiement › Stripe* | saisis par Pierre, jamais versionnés |
| Statuts | `UseOwnStatusesAsStateDefaults` | Stripe pose le statut **par défaut** de l'état, parfois par requête SQL directe : nos statuts deviennent ces défauts |

Côté Hyvä, le thème enfant retire ce que Stripe injecte hors du tunnel (`default/StripeIntegration_Payments/layout/`) : feuille `wallets.css` sur toutes les pages, boutons express et messages de la fiche produit, entrées « My Payment Methods » et « My Subscriptions » du compte. Le gabarit de totaux de commande que Stripe impose reste écrasé par la redéclaration Hyvä : la ligne d'emballage s'affiche (vérifié sur `sales/guest/view`).

**Webhooks** : le module crée lui-même l'endpoint `<URL de base>/stripe/webhooks` dans le compte Stripe à l'enregistrement des clés (`automatic_webhooks_configuration`), sinon `bin/magento stripe:webhooks:configure`. Stripe refuse une URL non publique : en local, l'avertissement « could not be configured automatically » est normal. Sur le serveur, `/stripe/webhooks` est public (seule l'administration est filtrée par nginx). Le paiement par carte est **encaissé et facturé dès la commande** ; les webhooks servent aux remboursements et litiges faits depuis Stripe et aux moyens différés.

**Pages juridiques** : `NameStripeInLegalPages` remplace les trois phrases exactes citant Mollie (CGV, confidentialité) ; une phrase retouchée dans l'admin n'est jamais réécrite.

**`env:check`** : module et méthode actifs (erreur sur le serveur, avertissement en local), mode et clés, clé publique cohérente avec le mode (`pk_test_` / `pk_live_`), webhooks automatiques, boutons express **hors** du formulaire de paiement, Apple Pay / Google Pay masqués.

Recette locale du 23/10/2026 : relais + cadeau + CGV, carte de test 4242 → commande `000000025` en **Paiement reçu**, 30,90 € capturés, facture `000000010` avec la ligne d'emballage, seul « Carte bancaire » proposé pour le relais. Pas encore recettés : webhooks, remboursement depuis Stripe, emails reçus, Apple Pay / Google Pay (domaine à déclarer dans Stripe), refus et 3-D Secure — sur le serveur en mode test.

### Statuts

| Évènement | Statut |
|---|---|
| Paiement Stripe en attente (moyen différé) | En attente de paiement |
| Paiement Stripe capté (à la commande) | Paiement reçu → email du lot 7 |
| Retrait encore « nouveau » facturé par Céline | Paiement reçu → email du lot 7 (statut par défaut de `processing`) |
| Commande de retrait créée, paiement sur place | `pending`, affichée « En attente de paiement » |
| Retrait payé sur place, prêt | « Prête pour retrait » posé par Céline (état `new` conservé) → email avec rendez-vous et « Le règlement se fait sur place » |
| Retrait payé sur place, remis | Facture → Paiement reçu (email), puis expédition → Livrée |
| Commande de retrait payée en ligne | Paiement reçu → email du lot 7 |
| Expédition d'un colis | Expédiée (+ email d'expédition natif) |
| « Expédition » d'un retrait (remise en main propre) | Livrée |

Un statut posé à la main par Céline n'est jamais réécrit. L'email de virement esquissé au lot 7 n'avait pas de gabarit : rien à retirer ; les mentions « virement » des blocs, du pied de page et du styleguide sont supprimées.

### Mentions et affichage

« TVA non applicable, art. 293 B du CGI. » : réglage *Madame Aiguille › Mentions légales*, imprimé en pied de chaque page des **factures PDF**, en pied de **tous les emails** (`{{config}}` autorisé par `di.xml`), sous le prix et dans le copyright. Rassurance, pied de page et bandeau ne promettent plus que Mondial Relay, le retrait, la carte bancaire ou le paiement sur place, 4 à 5 jours ouvrés et le franco à 60 €. **TikTok** remplace Pinterest.

### Pièges rencontrés

- **CSP bloquante du tunnel** (Magento ≥ 2.4.7) : le widget Mondial Relay injecte un script inline (`MondialRelayLanguage`) et des `onclick` inline. Le script et trois gestionnaires statiques sont autorisés par empreinte ; le composant définit aussi la variable lui-même ; les `onclick` de la liste sont retirés en phase de capture et l'action est rejouée par `FocusOnMap`. Les onglets Horaires / Photo de l'infobulle restent bloqués (identifiants variables).
- **`populateWithArray()` ignore les clés sans setter** : un fieldset ne suffit pas pour reporter un champ maison du panier vers la commande. Adresse : plugin `afterConvert` sur `ToOrderAddress`. Commande : `QuoteManagement` fusionne en plus par `mergeDataObjects()` → observateur sur `sales_model_service_quote_submit_before`.
- **Titre d'un segment de total** : l'API ne le rend que si c'est une `Phrase` ; une chaîne donne un titre vide.
- **Ordre des totaux du tunnel** : fixé par *Ventes › Ordre des totaux du tunnel* (`sales/totals_sort`) ; un `sortOrder` maison doit s'y intercaler (livraison 30, taxe 40).
- **Clé de traduction avec deux-points** dans un gabarit Knockout (`translate="'Votre rendez-vous :'"`) : le préprocesseur produit une liaison invalide et Knockout abandonne tout le sous-arbre, sans erreur visible.
- **Fichiers statiques figés en développement** : `Cache-Control: immutable`, un an. Ni Ctrl+Maj+R ni le vidage du cache ne suffisent pour un JS chargé par RequireJS : supprimer `pub/static/deployed_version.txt` (régénéré à la requête suivante). Le dictionnaire `pub/static/frontend/Magento/luma/fr_FR/js-translation.json` se régénère de même, puis vider `mage-translation-storage` dans le `localStorage` du navigateur. La page du tunnel elle-même peut aussi rester en cache : recharger par une URL différente.
- **Nouvel argument `di.xml` (commande CLI, plugin)** : `setup:di:compile`. Une compilation lancée pendant que php-fpm sert des pages peut échouer sur « directory not empty » : relancer.
- **Message natif trompeur** : un produit sans stock vendable donne « Some of the products are disabled » au passage de commande par l'API.
- **Stripe sans clés** (lot 8) : le module ne publie aucune configuration (`isInitialized()`), et les composants `future_subscriptions` et `express_checkout` remplissent la console d'erreurs. Elles disparaissent dès que les clés du mode sont saisies.
- **Stripe et les statuts** : pas de réglage de statut par état comme chez Mollie ; le module lit `getStateDefaultStatus()` et enregistre parfois l'état par `saveOrderFields()` (SQL direct, sans évènement de sauvegarde). Un observateur ne suffit pas : les statuts du lot 7 sont les statuts par défaut de leurs états.
- **Formulaire Stripe et automatisation du navigateur** : les champs sont dans des iframes ; le premier clic ne donne pas toujours le focus, passer d'un champ à l'autre au clavier (Tab).
- **`{{depend}}` imbriqués dans un gabarit d'email** : la directive associe le `{{depend}}` extérieur au premier `{{/depend}}` rencontré ; le reste part en directive orpheline et le rendu lève une `TypeError` (envoi abandonné, journalisé « Échec de la notification »). À l'intérieur d'un `{{depend}}`, conditionner avec `{{if}}`. Corrigé le 30/10/2026 dans `ready_for_pickup.html` (lien d'itinéraire).
- **Apple Pay et Google Pay invisibles** : tant que l'emplacement express « Checkout, within payment form » est inactif, le module passe `wallets: never` au formulaire de paiement. Corrigé le 30/10/2026 (défauts du module Checkout, réglé dans l'admin du serveur par Pierre) ; `env:check` le signale.
- **Statut introuvable dans l'administration** : la liste de *Historique de la commande* ne propose que les statuts rattachés à l'**état** courant. Une commande payée sur place reste `new` jusqu'à sa facture : « Prête pour retrait » (rattaché à `processing`) n'y apparaissait pas avant le 30/10/2026.
- **`Order::getPayment()` sur une commande non enregistrée** : interroge la base (et plante en test unitaire, fabrique absente). Ne le lire que si `getEntityId()` est renseigné.
- **Conteneur vide `.payment-method.stripe-payments.mobile`** en tête des moyens de paiement : c'est l'emplacement des boutons express (coupés), pas la méthode « Carte bancaire ».

### Recette du 09/10/2026

- Spike : widget avec `BDTEST`, points en FR (37800), BE (1000), LU (1611, 2449, 4011, 9010), sélection et callback.
- Tarifs par l'API : FR 5,50 € et BE / LU 6,50 € pour un sac de 0,25 à 0,5 kg ; Suisse sans tarif ; 0 € au-delà de 60 € ; plus de méthode « Livraison gratuite » séparée.
- Import : à blanc, réel, rejoué ; CSV invalide refusé, grille intacte.
- Point relais dans le navigateur : 7 points autour de Saint-Épain, sélection au clic sans erreur CSP, blocage de l'étape sans point, refus serveur sans point ou hors zone, adresse du panier inchangée, adresse de commande = point (`FR-087807`).
- Retrait : FR seulement, 0 €, « Paiement sur place » seul ; point relais : paiements en ligne seuls.
- Rendez-vous : 65 créneaux sur 3 semaines au 09/10 (premier : jeudi 15 à 9 h, prévenance 48 h) ; **collision** de deux paniers sur le même créneau → le second refusé ; créneau retiré de l'API puis rendu à l'annulation ; commande passée dans le navigateur, description et réservation conformes.
- Statuts : commande Mollie en « En attente de paiement » ; retrait facturé puis expédié → « Livrée ».
- Emballage : segment « Emballage cadeau 2,00 € » placé après la livraison ; commande à 34 € dont 2 € ; facture à 34 €, reste dû 0 ; ligne présente dans l'email et le PDF.
- Mentions : PDF de facture, directive `{{config}}` des emails en mode strict, sous le prix, copyright.
- Visuel à 1440 et 390 px : fiche produit (rassurance, mention), panier (barre à 60 €, rassurance, bandeau corrigé), tunnel à 375 px sans débordement.
- Administration : **pas de session disponible pour l'agent** ; structure des sections *Madame Aiguille* (Mondial Relay, Retrait, Emballage, Mentions légales) et *Méthodes de livraison* chargée sans erreur, grille des plages rendue avec ses valeurs par défaut. Contrôle visuel à faire par Pierre (§23).
- Tests unitaires : **85 tests, 228 assertions**. `phpcs --standard=Magento2` : 0 erreur ; avertissements de docblocks absents, comme le reste du projet.
- `/styleguide` : **aucun état ajouté**. Les composants du lot vivent dans le tunnel Luma, que la page Hyvä ne sait pas rendre ; leur démonstration se fait dans le tunnel lui-même. Les textes alignés (rassurance, mention sous le prix) apparaissent dans les vrais blocs de la fiche et du panier.
- Paiement Mollie de bout en bout **non bouclé par l'agent** : les champs carte de la page de test Mollie sont des iframes qui refusent la saisie simulée. La commande `000000005` attend son paiement de test.


## 27. Habillage du tunnel et confirmations (lot 6b)

Livré le 09/10/2026 sur `lot-6b-habillage-tunnel`, depuis `main` (`8ee229c`). Pierre a demandé de reprendre aussi la mise en page du récapitulatif des maquettes, confirmé téléphone et CGV obligatoires, newsletter facultative décochée. Les méthodes Mollie sont provisoires à valider avec Céline. Pas de nouveau champ « Message pour Céline » en l’absence d’arbitrage : le message cadeau natif du panier reste disponible (**remplacé au lot 11** par la carte de l’option « Emballage et message cadeau », saisie à l’étape Livraison, §32).

### Thème, identité et en-tête / pied

Tous les chemins suivants partent de `shop/app/design/frontend/MadameAiguille/checkout/` :

| Mécanisme / écran | Fichiers réels |
|---|---|
| Déclaration Luma enfant | `registration.php`, `theme.xml`, `composer.json` (parent `Magento/luma`) |
| Palette et fontes | `web/css/source/_tokens.less`, `_theme.less`, `_typography.less` ; WOFF2 originaux dans `web/fonts/`, ignorés par Git, licences versionnées |
| Règles du tunnel | `web/css/source/_extend.less`, `_checkout.less` ; pas de Tailwind |
| Logo et favicon | `web/images/logo-madame-aiguille.svg`, `Magento_Theme/web/favicon.ico`, `web/images/favicon.svg` |
| Structure et récapitulatif | `Magento_Checkout/layout/checkout_index_index.xml`, `Magento_Checkout/web/template/summary.html` |
| Retour au panier et pied minimal | `Magento_Checkout/templates/header/back.phtml`, `footer.phtml` |
| Étapes / récapitulatif mobile | `Magento_Checkout/web/template/progress-bar.html`, `estimation.html` |
| Relais, rendez-vous et cadeau | `MadameAiguille_Checkout/web/template/relay-point.html`, `pickup-slot.html`, `gift-wrap.html`, `summary/gift-wrap.html` |
| Traductions propres au tunnel | `i18n/fr_FR.csv` |

`MadameAiguille_Theme/etc/config.xml` porte la valeur par défaut du fallback : `frontend/MadameAiguille/checkout`. Le layout natif, les champs UI et les renderers de paiement restent en place. Les actions et champs ont une hauteur de 48 px, les cibles des étapes et de la carte au moins 44 px ; focus visible, messages contrastés et palette centralisée. Le widget garde ses logos tiers et son avertissement `BDTEST` visible.

**Synchronisation manuelle des tokens** : reporter toute évolution de `default/web/tailwind/hyva.config.json` dans `_tokens.less`, comme pour les variables d’email. Ne pas changer une couleur en dur dans une règle. Conserver les variables structurelles de Luma, dont `@total-columns: 24` : les remplacer implicitement par les valeurs Blank fait déborder la colonne native.

### Livraison, paiement et récapitulatif

`requirejs-config.js` active des mixins de présentation du thème : `web/js/summary/full-mode.js` montre les totaux natifs dès la livraison, `expanded-items.js` garde les articles ouverts, `view/payment-title.js` traduit notamment le titre Klarna, `view/agreements-link.js` fournit l’URL de la page CGV. Aucun calcul de tarif n’est déplacé dans le thème. Les montants pendant la livraison sont **estimatifs**, une mention le précise ; le calcul final, cadeau et port compris, arrive avec l’enregistrement natif de l’adresse au passage au paiement. Le tiroir de récapitulatif mobile reste celui de Magento.

`web/js/view/relay-accessibility.js` donne aux résultats natifs du widget un rôle de bouton et un accès clavier : Entrée / Espace déclenchent le même clic, pris en charge par l’adaptateur CSP du lot 5. Il ne remplace ni la recherche ni la validation du point. La feuille tierce imposant Montserrat avec `!important`, le thème impose Sentient sur le widget avec la même priorité. Aucune règle ne masque le mode démonstration. Les onglets Horaires / Photo restent la limite CSP du lot 5.

**Correctif de recette RequireJS** : le widget recharge Leaflet dans son `init`, même si `window.L` existe. Sa déduplication compare seulement le `src` exact. Le chargement versionné `leaflet@1.9.4` du lot 5 était donc suivi de `leaflet/dist/leaflet.js`, enregistré comme module AMD anonyme ; le rendu natif des coordonnées au paiement échouait. `Checkout/view/frontend/requirejs-config.js` utilise désormais la même URL que le widget, chargée une seule fois par RequireJS. Cela rétablit le récapitulatif sans modifier sélection, validation ou calculs. Conséquence assumée : Leaflet suit l’URL distante de l’éditeur, comme le widget ; recetter ces dépendances lors des mises à jour.

### CGV obligatoires et newsletter facultative

Le data patch `Checkout/Setup/Patch/Data/EnableCheckoutAgreement.php` crée un **accord Magento natif actif et manuel**, toutes vues, et active `checkout/options/enable_agreements`. Il ne réécrit pas un accord déjà créé sous le même nom. Le texte complet reste dans la page CMS `cgv`, accessible sous la case ; son brouillon doit être validé avant ouverture. La validation cliente et `AgreementsValidatorInterface` refusent une commande sans l’identifiant de l’accord. Le bouton traduit indique « Commander avec obligation de paiement ».

La newsletter est rendue par `checkout/web/js/view/newsletter.js` et `checkout/Magento_Checkout/web/template/newsletter.html`, dans la région native `beforeMethods`. Sa valeur initiale est toujours `false`. Le hook Magento de placement de commande ajoute uniquement le booléen `madameaiguille_newsletter` dans `paymentMethod.additional_data`.

La logique est dans `MadameAiguille_Checkout` : `Model/Newsletter/ConfigProvider.php` respecte l’activation de la newsletter et l’autorisation des inscriptions invitées ; `Plugin/Checkout/CaptureNewsletterConsent.php` normalise et conserve le consentement dans les informations de paiement ; `Observer/SubscribeNewsletter.php`, sur `sales_model_service_quote_submit_success`, appelle le `SubscriptionManagerInterface` natif avec l’email et le store de la commande invitée, ou `subscribeCustomer` pour rattacher l’abonnement au compte connecté. Le refus des inscriptions invitées est aussi vérifié côté serveur. Une case vide ne désinscrit jamais un abonnement existant. Une erreur newsletter est journalisée sans faire échouer une commande déjà créée. Le service natif applique la confirmation email, activée en local. Réception et clic de confirmation restent à recetter avec SMTP au 8a.

### Succès, échec et création de compte — thème Hyvä

Les surcharges restent dans `default/Magento_Checkout/` : layouts `checkout_onepage_success.xml` / `checkout_onepage_failure.xml`, `templates/success.phtml`, `onepage/failure.phtml`, `registration.phtml` et `confirmation/delivery.phtml`. Titres de page et contenus sont français, avec les blocs et URL natives. L’échec invite à vérifier et réessayer, sans affirmer qu’aucun débit n’a eu lieu. La restauration du panier demeure à la charge du retour Mollie natif ; le thème ne supprime ni ne recrée de panier.

`Checkout/ViewModel/Confirmation.php` lit uniquement la **dernière commande de la session**, jamais un identifiant fourni dans l’URL. Pour le retrait, il réutilise `Model/Pickup/EmailVariables` (rendez-vous français, lieu, itinéraire). Pour le relais, il prend l’adresse de livraison de la commande, déjà transformée au lot 5. Les `.phtml` se limitent à l’affichage échappé. Une adresse sans données métier ne produit pas de faux détail de livraison.

Le lien « Créer mon compte » après commande conserve `getCreateAccountUrl()` et la délégation Magento vers le formulaire Hyvä natif, prérempli. Ce formulaire possède le mécanisme reCAPTCHA natif ; **il n’est pas activé en local**, faute de configuration du type et de clés validées pour le domaine final. Aucun CAPTCHA factice n’a été ajouté. Activation et contrôle serveur : 8a.

### Styleguide, recette et limites

`/styleguide#sg-checkout` montre les deux vraies cartes de livraison via `ViewModel/ConfirmationExamples` : commandes non persistées, même ViewModel et même gabarit que le succès réel. L’état d’échec est également présenté. Le tunnel Knockout se recettera toujours dans sa vraie page Luma avec un panier.

Recette détaillée et captures : `docs/recettes/lot-6b.md`, dossier `docs/recettes/lot-6b/`. Livraison et paiement contrôlés à **1440 / 390 px**, relais sélectionné au clavier et au clic, retrait avec cadeau, erreurs de champs/créneau/CGV, totaux 20 € en retrait et 24,90 € en relais. Deux commandes locales invitées `000000021` et `000000022`, toutes deux **annulées dans l’admin** ; aucune réservation de créneau restante. Succès réel retrait aux deux tailles, gabarit d’échec natif aux deux tailles. Succès relais alimenté par le vrai ViewModel dans le styleguide et tests, sans paiement en ligne complet. Compte et panier restent Hyvä, sans RequireJS / Knockout.

Administration ouverte dans la session fournie par Pierre : Theme Fallback, accord et options CGV, newsletter et abonnés, reCAPTCHA Storefront, sections Madame Aiguille, transporteurs, moyens de paiement, retrait créé puis annulé, facture existante. La grille d’avoirs est vide ; facture / avoir avec emballage restent en recette 8a. Paiement complet, annulation Mollie avec restauration, emails reçus, reCAPTCHA actif et connexion / session expirée sont consignés au §23, sans être déclarés validés.

Validation : **106 tests unitaires, 282 assertions**, aucune erreur PHPCS Magento2 sur les 18 fichiers PHP/PHTML touchés (avertissements de docblocks et de longueur, dont le styleguide existant). `setup:upgrade --keep-generated`, `setup:di:compile`, déploiement statique du thème et build Hyvä réussis. CSS Hyvä servi et compilé **identiques : 205 564 octets**. CSS Luma générés et servis également identiques : mobile **748 490 octets**, ordinateur **158 330 octets**.

### Builds, cache et provisionnement

- **Deux builds séparés** : Tailwind pour `default`, `setup:static-content:deploy -f --theme MadameAiguille/checkout fr_FR` pour Luma. Annoncer les commandes Magento avant exécution. Pierre a autorisé leur génération de fichiers dans `pub/static` ; cela n’autorise aucune édition manuelle de ces fichiers.
- Un déploiement statique réussi peut conserver un ancien CSS. Pour repartir proprement, utiliser le service Magento `DeployStaticFile::deleteFile("frontend/MadameAiguille/checkout")` et le filesystem Magento pour son cache `var/view_preprocessed/pub/static/frontend/MadameAiguille/checkout`, puis régénérer. Contrôler la taille ou le contenu effectivement servi et le numéro de version des URLs.
- Après modification de layout/traduction : nettoyer `layout block_html translate`, puis une URL de recette différente si le HTML reste ancien. Le dictionnaire propre au thème évite de dépendre du paquet français pour ses clés ; les chaînes composées doivent utiliser la clé source exacte (ex. `%1: Line %2`).
- Les WOFF2 Sentient ne sont **pas** distribués dans Git. Provisionner les originaux Fontshare dans les deux thèmes avant compilation (README). La branche séparée `traduction-fr` n’a pas été intégrée implicitement.
- Dans la recette navigateur, une simple affectation de champ peut ne pas déclencher les événements Knockout : saisir au clavier et quitter le champ avant validation. Les tests utilisent des données fictives et annulent les commandes dans l’administration.

## 28. Langue française

Fait le 09/10/2026 sur la branche `traduction-fr`, à la demande de Pierre, après le lot 6b.

### D'où viennent les traductions

Le paquet officiel `magento/language-fr_fr` (100.4.1) installé avec Magento est **vide** : il ne contient que `language.xml` et `registration.php`. La boutique s'appuie donc sur ces dictionnaires :

| Source | Contenu | Où modifier |
|---|---|---|
| `community-engineering/language-fr_fr` (0.0.64, OSL-3.0 / AFL-3.0) | Paquet du programme de traduction communautaire de Magento, généré depuis Crowdin : **11 168 chaînes** de tous les modules, vitrine et administration | Jamais dans `vendor/` : surcharger la clé dans un dictionnaire ci-dessous |
| `app/design/frontend/MadameAiguille/default/i18n/fr_FR.csv` | Vitrine Hyvä : textes des lots précédents, plus ~160 clés propres à Hyvä absentes du paquet (libellés d'accessibilité de l'en-tête, messages de validation des formulaires, pagination, filtres, recherche, compte), et les sujets d'e-mails à apostrophe | Ici pour tout texte de la vitrine **et pour les chaînes rendues côté serveur dans le tunnel** (voir ci-dessous) |
| `app/design/frontend/MadameAiguille/checkout/i18n/fr_FR.csv` | Tunnel Luma : chaînes **JavaScript et Knockout** (`js-translation.json` du thème) | Ici pour les gabarits Knockout du tunnel |
| `app/code/MadameAiguille/*/i18n/fr_FR.csv` | Chaînes des modules maison, valables aussi dans l'administration | Avec le module concerné |

Ordre de priorité : module < paquet de langue < thème. Une clé du thème l'emporte toujours sur le paquet ; une clé de module ne l'emporte **pas** sur le paquet (en admin, « Gift wrapping » sort donc « Emballage-cadeau », traduction du paquet).

### Pièges

- **Chaînes PHP du tunnel** (libellés construits côté serveur, comme `"%1: Line %2"` des lignes d'adresse dans `AttributeMerger`) : la traduction est chargée avec le thème Hyvä **avant** que le fallback ne bascule la page vers le thème `checkout`. Elles se traduisent donc dans le dictionnaire du thème `default`, pas dans celui du tunnel.
- **Sujets d'e-mails** : `{{trans}}` échappe le texte ; une traduction avec apostrophe droite donne `&#039;` dans l'objet du message. Les sujets concernés sont retraduits avec l'apostrophe typographique `’`, comme le reste du site. Le corps des e-mails n'est pas touché par ce défaut.
- **Langue de l'administration** : elle se règle **par utilisateur** (*Paramètres du compte › Langue de l'interface*). Le compte `admin` local est en `en_US`.
- Les dictionnaires JS se régénèrent en supprimant `pub/static/frontend/*/*/fr_FR/js-translation.json` et `pub/static/deployed_version.txt`, puis `mage-translation-storage` dans le `localStorage` (§26).

### Recette du 09/10/2026

- Vitrine : texte visible et attributs `aria-label`, `placeholder`, `title` relevés sur 13 pages (accueil, catégorie, fiche, recherche avec et sans résultat, contact, connexion, création de compte, mot de passe oublié, 404, panier, pages CMS) : tout est en français, y compris l'en-tête (« Ouvrir le menu », « Ouvrir ou fermer le mini-panier »).
- Relevé statique : plus aucune clé anglaise sans traduction dans les gabarits de `MadameAiguille/default`, `hyva-themes/magento2-default-theme`, `magento2-theme-module`, `magento2-email-module`, `magento2-mollie-theme-bundle` et `mollie/magento2-hyva-compatibility`.
- Tunnel réel, étapes Livraison (retrait) et Paiement : tout en français, « Adresse : ligne 1 / 2 » compris.
- E-mails rendus sans envoi, commande de test `000000018` : confirmation (cliente et invitée), facture, expédition, mise à jour, avoir, bienvenue, mot de passe oublié et modifié, changement d'e-mail, newsletter — corps et sujets en français.
- Confirmations et compte : états réels du `/styleguide` en français.
- Administration (par script, faute de session) : ventes, commandes, facture, expédition, avoir, produits, contenu, configuration, nos réglages ; « Shipping & Handling Information » ajouté au dictionnaire de `MadameAiguille_Checkout` (« Informations de livraison »).

### Limites

- Le paquet communautaire évolue : une mise à jour peut changer quelques formulations ; nos clés de thème restent prioritaires.
- Les écrans d'administration n'ont pas été vus par l'agent ; contrôle visuel par Pierre après passage de son compte en français.

## 29. Serveur, déploiement et contrôle d'environnement (lot 8a)

Mis en place les 09 et 10/10/2026 sur `lot-8a-preproduction`. La boutique s'installe **directement sur le domaine principal** `madame-aiguille.fr`, non indexée tant que les ventes ne sont pas ouvertes, sur le VPS OVH qui héberge d'autres sites de Pierre. Journal détaillé : `docs/recettes/lot-8a.md`.

### Pile du serveur

Ubuntu 26.04 LTS, alignée sur le poste de développement : PHP 8.5.4, MariaDB 12.3.3, OpenSearch 3.9, Valkey 9.0.4, RabbitMQ 4.3, nginx 1.28. Varnish 7.7, version de référence de Magento 2.4.9 (le poste a 9.1). Tout est provisionné par les scripts versionnés de `deploy/serveur/`, rejouables et sans secret ; leur mode d'emploi et leur état sont dans `deploy/serveur/README.md`.

| Service | Rôle | Écoute |
|---|---|---|
| nginx 443 | TLS (certificat unique `madame-aiguille.fr` + `www`), `www` et HTTP en 301 ; `X-Robots-Tag: noindex, nofollow` jusqu'à l'ouverture du 02/11/2026, retiré par `95-ouverture-ventes.sh` | public |
| Varnish | cache de pages, VCL généré par Magento | 127.0.0.1:6081 |
| nginx 8080 | backend de Varnish, `nginx.conf.sample` de la version en ligne | 127.0.0.1 |
| PHP-FPM, pool `madame-aiguille` | utilisateur système dédié sans connexion, socket lu par nginx | socket |
| Valkey | 6379 : sites Laravel (ex-Redis) ; 6380 : cache Magento (LRU) ; 6381 : sessions (persistées) | 127.0.0.1 |
| OpenSearch | recherche, nœud unique, 2 Go | 127.0.0.1:9200 |
| MariaDB, RabbitMQ | base `madame_aiguille`, vhost `/madame-aiguille` | 127.0.0.1 |

**Isolation** : PHP-FPM, le cron et toutes les commandes Magento tournent sous `madame-aiguille`. Le code appartient à Pierre et n'est que lisible par ce groupe ; `env.php` (0600) et `var/` (0700) ne sont lisibles que par lui. Une faille d'un autre site (`www-data`) n'atteint pas les secrets de la boutique, et une faille de Magento n'atteint pas le compte de Pierre, qui a sudo.

### Construire et publier

`.github/workflows/deploiement.yml`, construit **sans base de données** : `config.php` porte les sites, boutiques et thèmes (`app:config:dump scopes themes`, accord de Pierre). Conséquence : la structure *Magasins › Tous les magasins* ne se modifie plus dans l'administration, sans gêne pour une boutique à vue unique.

1. Composer (`COMPOSER_AUTH` : accès Hyvä et Magento), fontes originales téléchargées chez Fontshare et vérifiées par SHA-256 (`deploy/fontes.sh`, `deploy/fontes.sha256` : jamais versionnées, licence ITF), Tailwind, compilation DI, statiques `fr_FR` (vitrine et tunnel) et `fr_FR` + `en_US` (administration).
2. Sur demande (*Actions › Déploiement › Run workflow*, case « Publier ») : rsync en liens physiques vers `releases/<date>-<commit>/`, puis `deploy/bascule.sh`.
3. La bascule branche `env.php`, `var/` et `pub/media/` partagés ; **seulement si la base ou la configuration importée doivent évoluer**, maintenance, dump de la base dans `shared/sauvegardes/` et `setup:upgrade --keep-generated` ; puis lien `current` atomique, rechargement de PHP-FPM (OPcache figé entre deux versions) et nginx, caches vidés, `env:check`. Cinq versions conservées.

Retour arrière : `ssh <vps> 'bash -s -- <version>' < deploy/bascule.sh`, plus la restauration du dump si la version récente avait modifié la base. Le workflow ne se lance qu'à la main ; sans la case « Publier », il construit seulement, ce qui valide une branche sans rien mettre en ligne. Actions GitHub en versions Node 24 (`checkout@v7`, `cache@v6`, `setup-node@v7`).

Secrets du dépôt GitHub (jamais dans le code) : `COMPOSER_AUTH`, `SSH_PRIVATE_KEY` (clé personnelle de Pierre, à sa demande), `SSH_KNOWN_HOSTS` (clés d'hôte vérifiées), `DEPLOY_HOST`, `DEPLOY_PORT`, `DEPLOY_USER`.

### Installation neuve

`deploy/serveur/80-installer-magento.sh <version>`, une seule fois : base et compte RabbitMQ dédiés, mots de passe et chemin d'administration **générés sur le serveur** et confinés à `env.php`, `setup:install` (Valkey, OpenSearch, RabbitMQ, Varnish), mode production, robots `NOINDEX,NOFOLLOW`, double authentification par Google Authenticator, indexeurs « planifiés », grille Mondial Relay importée, VCL, cron, mise en ligne. Aucun compte administrateur n'est créé par le script : Pierre le crée lui-même.

Un patch reproduit la boutique locale sans jamais réécrire une valeur saisie : `Theme/Setup/Patch/Data/ConfigureStoreIdentity.php` (langue, fuseau, devise, informations de la boutique, expéditeurs `contact@madame-aiguille.fr`, thème Hyvä de la vue, logo, copyright avec mention de TVA, réseaux, URLs propres, télémétrie Adobe coupée) (le patch des moyens Mollie provisoires, `KeepProvisionalMollieMethods`, est retiré avec Mollie au lot 8 ; les réglages Stripe sont des défauts du `config.xml` du module Checkout). Le téléphone de la boutique n'est pas versionné (dépôt public) : il se saisit dans l'administration.

### Contrôle d'environnement

```bash
bin/magento madameaiguille:env:check                      # poste local
bin/magento madameaiguille:env:check --serveur            # serveur ouvert (avant l'ouverture : --noindex)
```

Lit la configuration **effective** (ScopeConfig, `env.php`, modules), sans afficher de secret : mode, URLs HTTPS, indexation (`NOINDEX` exigé avec `--noindex`, interdit sur un serveur contrôlé sans ce drapeau depuis l'ouverture), caches et sessions, OpenSearch, cron, double authentification, SMTP et expéditeurs, Stripe (module, mode, clés, webhooks automatiques, boutons express), reCAPTCHA des cinq formulaires (la connexion depuis le lot 11), code enseigne, franco, poids, mesure d'audience (§30), assistant IA (§31), fontes des deux thèmes. Sort en erreur si un réglage rend la boutique inutilisable. Fichiers : `Theme/Console/Command/CheckEnvironment.php`, `Theme/Model/Environment/*`, tests `Theme/Test/Unit/Model/Environment/`. Le contrôleur est injecté par proxy : toutes les commandes sont construites à chaque `bin/magento`, `setup:install` compris.

### Ouverture des ventes (lot 8, 02/11/2026)

Décision de Pierre : la boutique est indexée et totalement ouverte. Réalisé par déploiement de `Theme/Setup/Patch/Data/OpenStoreToSearchEngines.php`, puis `deploy/serveur/95-ouverture-ventes.sh` lancé par Pierre :

| Élément | État |
|---|---|
| Balise robots | `INDEX,FOLLOW` (le patch ; `80-installer-magento.sh` repose `NOINDEX` sur une installation neuve, le temps de sa recette) |
| En-tête nginx | `X-Robots-Tag` retiré de la configuration installée (copie `/etc/nginx/madame-aiguille.conf.avant-ouverture`) et du gabarit versionné. Le contrôle du script, lancé juste après le rechargement, peut encore voir l'en-tête servi par un ancien processus nginx |
| `robots.txt` | Servi par Magento : exclut `/checkout/`, `/customer/`, `/sales/`, `/wishlist/`, `/catalogsearch/`, `/newsletter/`, `/stripe/` et les URL de session, annonce le sitemap |
| Sitemap | `https://madame-aiguille.fr/media/sitemap.xml` : écrit dans `pub/media`, **partagé entre les versions** (un fichier de `pub/` disparaîtrait au déploiement suivant) ; régénéré chaque nuit à 0 h par le cron, ou *Marketing › Plan du site › Générer* |
| Page native anglaise | `privacy-policy-cookie-restriction-mode` désactivée (`DisableNativePrivacyPage`) : elle serait partie dans le sitemap |
| Contrôles | La bascule lance `env:check --serveur` sans `--noindex` ; un serveur encore en `NOINDEX` y est en erreur |
| Search Console | Domaine vérifié par TXT ; sitemap déclaré et indexation de l'accueil demandée par Pierre le 02/11/2026 ; alerte Safe Browsing levée |
| Emails | SPF, DKIM et DMARC alignés pour Zimbra et Brevo (vérifié sur Gmail et Proton) ; DMARC passé en `p=quarantine` le 02/11/2026 |

### Site de documentation (02/11/2026)

`https://guide-magento.pierrebultez.com` présente trois documents de `docs/` comme un site de documentation (navigation latérale, sommaire de page, recherche, mode sombre) : le guide du back-office, cette documentation et l'aide-mémoire des commandes. **Source unique : `docs/`.** `docs-site/scripts/generer-pages.mjs` en tire une page par section `##` (les `###` alimentent le sommaire), une page « Présentation » du texte d'introduction, la barre latérale (sections du thème groupées par sujet), transforme « §N » en lien vers la section N, copie les captures, et enveloppe chaque page dans `::: v-pre` (Vue interpréterait sinon les `{{ … }}` des gabarits d'email, même en code en ligne). Les pages générées ne sont pas versionnées.

| Quoi | Où |
|---|---|
| Configuration (menu, recherche, libellés, lien vers la source GitHub, `noindex`) | `docs-site/src/.vitepress/config.mts` |
| Couleurs de la boutique, clair et sombre | `docs-site/src/.vitepress/theme/custom.css` |
| Accueil | `docs-site/src/index.md` |
| Page **Lighthouse** (jauges, métriques, avant / après, façon PageSpeed Insights) | page `docs-site/src/lighthouse.md`, composant `theme/components/LighthouseRapport.vue`, données `docs/audits/lighthouse.json` produites par `docs-site/scripts/resumer-lighthouse.mjs` depuis les rapports JSON de Lighthouse (non versionnés) ; marche à suivre sur la page même |
| Groupes de la barre latérale du thème | `DOCUMENTS` dans `docs-site/scripts/generer-pages.mjs` (une section sans groupe fait échouer le build) |
| Hébergement | `deploy/serveur/96-guide-magento.sh`, `deploy/serveur/nginx/guide-magento.conf` ; publication `docs-site/publier.sh` |

Non indexé (balise robots, `robots.txt`, en-tête nginx), mais public : comme le dépôt, il ne contient aucun secret.

### Pièges rencontrés

- **Cache du site guide-magento** : sans `Cache-Control`, le navigateur gardait les anciennes pages et l'ancien favicon après `docs-site/publier.sh`. Le gabarit `deploy/serveur/nginx/guide-magento.conf` envoie `no-cache` (revalidation à chaque visite) ; sur le serveur déjà installé, `deploy/serveur/98-cache-guide.sh` l'ajoute.
- **Taille des envois derrière Varnish** : `client_max_body_size` doit figurer dans **les deux** blocs nginx, TLS (443) et backend (8080). Sans lui, le backend garde 1 Mo et répond 413 à une photo de contact de quelques Mo (02/11/2026, `97-taille-envois.sh`).
- **Rôle d'administration restreint et double authentification** : sans le droit `Magento_TwoFactorAuth::tfa` (*Système › Permissions › Two Factor Auth*), un rôle restreint est refusé à l'étape du code. Toujours tester un nouveau rôle avec un vrai compte, jusqu'au tableau de bord.
- **Adresses de l'administration** : saisies sans leur clé de sécurité (`/key/…`), elles renvoient au tableau de bord ; naviguer par le menu.
- **Configuration DI compilée en mode développeur** : après un `setup:di:compile`, un nouveau plugin déclaré dans `di.xml` est ignoré jusqu'à la compilation suivante.
- **Rapport de stock faible (MSI)** : il ne liste que les articles qui ont une ligne dans `inventory_low_stock_notification_configuration`, créée à l'enregistrement du produit dans l'administration ; un produit créé par script n'y apparaît jamais.
- **Paiement en ligne** : Mollie 3.1.3 ne facturait que par le webhook (8a). Stripe, qui le remplace au lot 8, encaisse et facture dès la commande ; ses webhooks (`POST /stripe/webhooks`, public) servent aux remboursements, litiges et moyens différés (§26).
- **La mise à niveau Ubuntu 25.10 → 26.04 retire PHP 8.4 sans installer 8.5** : les sites PHP tombent en 502 jusqu'à l'installation de PHP 8.5 et la bascule des sockets nginx. Elle désactive aussi les dépôts externes (`*.list.disabled`), remis au format deb822.
- **Elasticsearch 9 dimensionne son tas sur la moitié de la RAM** par défaut ; Magento 2.4.9 embarque un client Elasticsearch 8 : OpenSearch 3 retenu.
- **OpenSearch 3 à l'installation** exige un mot de passe administrateur et dépose des certificats de démonstration aux clés publiques : mot de passe aléatoire non conservé, sécurité désactivée en écoute locale, certificats supprimés.
- **`setup:install` n'a pas `--keep-generated`** : il peut vider le code généré par le build ; le script d'installation le détecte et le reconstruit pour cette seule fois.
- **Magento vérifie que `app/etc` est inscriptible** avant d'écrire `env.php` : la bascule l'ouvre au groupe pour chaque version.
- Le garde-fou de l'agent refuse les modifications des ressources partagées du VPS (nginx et PHP des autres sites, certificats) : ces étapes sont livrées en scripts relus et lancés par Pierre.

### Installation du 10/10/2026 et réglages faits à la main

- Version en ligne `20261010-073014-090e1ba` (build de `090e1ba`), installée par le script 80 ; compte administrateur créé par Pierre (`admin:user:create`), double authentification associée.
- **SMTP** : réglages non secrets posés par `config:set` (Brevo, 587, LOGIN, TLS, identifiant) ; le mot de passe, champ non « sensible » pour Magento, a été saisi par Pierre en ligne de commande, saisie masquée (`read -rsp` puis `config:set`, qui le chiffre). L'administration était inaccessible avant : la double authentification attend un email.
- **Paiement** (lot 8) : Stripe remplace Mollie ; clés saisies par Pierre dans l'administration, endpoint `https://madame-aiguille.fr/stripe/webhooks` créé dans le compte Stripe par le module (sinon `stripe:webhooks:configure`).
- Restent : clés reCAPTCHA, catalogue réel, téléphone de la boutique (§23).

### Accès à l'administration et alerte Chrome

Le 10/10/2026, Chrome a affiché « Site dangereux » sur l'administration : sa protection en temps réel a pris pour de l'hameçonnage le formulaire de connexion standard de Magento (titre « Admin Magento », logo Adobe, champ mot de passe) servi sur un domaine neuf à la vitrine encore vide. Audit en lecture seule : aucune injection dans la configuration ni le CMS, aucun PHP dans les médias, un seul administrateur, aucun fichier modifié hors `setup:install` ; l'intégration « Magento Analytics user » vient du cron natif. Le rapport de transparence Safe Browsing n'avait aucune donnée sur le domaine.

Réponse : `deploy/serveur/90-acces-admin.sh` génère `/etc/nginx/snippets/madame-aiguille-admin.conf` (hors dépôt, contient le chemin de l'administration) inclus par la configuration versionnée : `satisfy any` — une IP de la liste passe, toute autre doit fournir l'identifiant et le mot de passe HTTP (hachage SHA-512 dans `/etc/nginx/madame-aiguille-admin.htpasswd`, choisi par Pierre). Vitrine, tunnel et webhook restent publics ; le robot de Google reçoit un 401 et ne voit plus le formulaire. Signalement envoyé à Google Safe Browsing ; propriété Search Console créée (aucun problème de sécurité). Ajouter l'IP de Céline en relançant le script avec les deux adresses.

Comptes au 02/11/2026 : celui de Pierre (*Administrators*) et celui de Céline (rôle **« Atelier »**, français, double authentification Google Authenticator). Son IP n'est pas encore connue : hors liste, elle passe par l'identifiant et le mot de passe HTTP. Guide : `docs/guide-back-office.md`.

### Recette du 10/10/2026

Écrans de production capturés à 1440 et 390 px (`docs/recettes/lot-8a/`) : accueil, contact, CGV (brouillon visible), panier vide, connexion, 404 ; dimensions lues dans le DOM (390 : aucun défilement horizontal ; 1440 : 1425 utiles hors barre de défilement), quatre fontes chargées, aucune ressource en erreur. CSS servies identiques aux construites. Redirections HTTP et `www` en 301, `X-Robots-Tag` et robots `NOINDEX,NOFOLLOW`, Varnish MISS puis HIT et purge par Magento, cron, 14 indexeurs planifiés, `env:check --serveur --noindex` à 0 erreur, administration à 401 hors liste. Les cinq autres sites du VPS à 200 après chaque étape.

Non recetté faute de catalogue réel et de clés reCAPTCHA : paiement et retour Mollie, emails reçus, newsletter, reCAPTCHA, pièces de vente avec emballage, tunnel et compte à 1440 / 390 sur le serveur, sections d'administration (inaccessibles à l'agent : liste d'IP et double authentification). Reporté au début du lot 8 (§23).

### Suivi du 11/10/2026 : Safe Browsing, reCAPTCHA, CAPTCHA natif

- **Search Console** : `madame-aiguille.fr` classé « pages trompeuses » (rapport Safe Browsing : certaines pages dangereuses ; `www` sain). Le journal nginx montre deux robots Google sur le formulaire de connexion de l'administration le 10/10 à 17:45 et 17:49, **avant** sa fermeture ; depuis, l'administration répond 401 (chemin, `/index.php/`, mot de passe oublié, IP directe) et Google ne visite que la vitrine. Réexamen demandé par Pierre.
- **reCAPTCHA v2 invisible** activé par Pierre : vitrine (création de compte, connexion, contact, newsletter, mot de passe oublié, avis, envoi à un ami) et administration (connexion, mot de passe oublié). Côté serveur, la vérification fonctionne : connexions à l'administration acceptées après activation ; envoi sans jeton refusé (« Can not resolve reCAPTCHA parameter » au journal, message technique affiché, comportement prévu de Magento). L'avertissement « Votre clé ne demande pas de scores » de la console Google tient à l'absence d'envoi réel avec jeton depuis la création de la clé ; à revoir après un premier envoi du formulaire de contact. Secours si Google ne répond plus : `docs/commandes-et-deploiement.md`.
- **CAPTCHA image natif** : actif par défaut dans Magento 2.4.9 (`customer/captcha/enable = 1`, mot de passe oublié et connexion après échec), coupé en local mais pas repris par l'installation neuve. Coupé par Pierre sur le serveur ; `Theme/Setup/Patch/Data/DisableNativeStorefrontCaptcha.php` le reproduit sur une installation neuve sans réécrire une valeur saisie.
- Les `POST /app/etc/config.php` du journal nginx viennent du serveur lui-même : contrôle de sécurité natif de Magento (`AdminNotification/Model/System/Message/Security.php`), qui vérifie à chaque passage dans l'administration que `config.php` n'est pas exposé ; la réponse 404 est la bonne.

## 30. Mesure d'audience (lot 9)

Lot ouvert et livré le 03/11/2026, après la clôture du développement. **Matomo On-Premise 5.14.2**, auto-hébergé sur
`https://stats.madame-aiguille.fr`, mesure le trafic de base (visites, pages vues, entrées et sorties, sources,
appareils, pays, recherche interne, pages introuvables) **sans cookie et sans bannière**, dans le cadre de l'exemption
de consentement de la CNIL. La démonstration critère par critère est dans `docs/conformite/matomo-cnil.md`. La
boutique ne dépend jamais de Matomo : s'il ne répond pas, seule la mesure échoue.

### Serveur

| Élément | Où |
|---|---|
| Installation, rejouable | `deploy/serveur/99-matomo.sh` (lancé par Pierre) : vérifie le DNS et les extensions PHP, télécharge le paquet officiel et vérifie sa **signature GPG** contre l'empreinte publiée par Matomo (`F529 A270 0847 7483 777F C23D 63BB 30D0 E5D2 C749`, clé des versions ≥ 4.8.0), crée l'utilisateur système `matomo`, la base et l'utilisateur MariaDB `matomo` (mot de passe généré dans `~/matomo-mariadb.txt` de Pierre, 0600), le pool PHP-FPM, l'hôte nginx, le certificat, le cron et la rotation des journaux |
| Code | `/var/www/matomo`, propriété de `matomo` (groupe lu par `www-data` pour les fichiers statiques) |
| PHP | pool `deploy/serveur/php-fpm/matomo.conf` → `/etc/php/8.5/fpm/pool.d/matomo.conf`, socket `/run/php/php8.5-fpm-matomo.sock`, processus à la demande. PHP 8.5 : la branche 5.x de Matomo est testée en 8.5 par ses tests automatiques (relevé du 03/11/2026) |
| nginx | `deploy/serveur/nginx/matomo.conf` → `/etc/nginx/sites-available/matomo`. N'exécute que `index.php`, `matomo.php`, `piwik.php` ; refuse `config/`, `tmp/`, `core/`, `lang/`, `tests/`, `/console`, les `.ini`, les autres `.php` et les fichiers cachés ; `libs/`, `vendor/`, `plugins/`, `misc/` refusés sauf leurs ressources statiques. En-têtes `noindex`, `nosniff`, `Referrer-Policy` répétés dans chaque `location` qui pose un en-tête |
| Archivage | crontab de `matomo` : `core:archive` à la 5ᵉ minute de chaque heure, journal `/var/log/matomo/archive.log` ; l'archivage déclenché par le navigateur est coupé dans Matomo. Les tâches planifiées (rapport mensuel par email, mise à jour de la base DB-IP) passent par ce cron |
| Journaux | `/var/log/matomo/` (archivage, PHP-FPM), `/var/log/nginx/matomo.*.log` ; rotation hebdomadaire, huit semaines |

Réglages faits par Pierre dans Matomo (roue dentée) : super-utilisateur avec double authentification ; site 1
« Madame Aiguille » limité à `https://madame-aiguille.fr`, e-commerce désactivé, paramètre de recherche `q` ; IP de
Pierre exclue ; IP tronquée de 2 octets, aussi pour la géolocalisation ; données brutes supprimées après 760 jours
(25 mois), rapports agrégés gardés ; archivage navigateur coupé ; SMTP Brevo ; compte de Céline en lecture seule ;
rapport mensuel par email vers `contact@madame-aiguille.fr`.

### Module `MadameAiguille_Analytics`

| Fichier | Rôle |
|---|---|
| `etc/adminhtml/system.xml`, `etc/config.xml`, `etc/acl.xml` | Section *Boutiques › Configuration › Général › Mesure d'audience* (ressource `MadameAiguille_Analytics::config`) : activation, adresse de Matomo, identifiant du site. **Vides par défaut** : rien n'est rendu en local ni dans le build. Sur le serveur, valeurs posées par `config:set` (jamais dans `config.php` ni `env.php` versionnés) |
| `Model/Config.php` | La mesure n'est « prête » qu'activée, avec une adresse **https** et un identifiant entier positif |
| `view/frontend/layout/default.xml` | Bloc `madameaiguille.analytics.tracker` dans `head.additional` — layout de module, donc appliqué à la vitrine Hyvä **et** au tunnel Luma. Pas dans `default_head_blocks.xml`, où Magento regroupe les ressources (piège du favicon, lot 8) |
| `view/frontend/templates/tracker.phtml`, `ViewModel/Tracker.php` | Une seule balise `<script src="…/tracker.js" data-url data-site-id async>`, plus `data-page="search"` avec `data-search-keyword` et `data-search-count` (layout `catalogsearch_result_index.xml`) ou `data-page="not-found"` (layout `cms_noroute_index.xml`). Rien de propre au visiteur : mot-clé et nombre de résultats dépendent de l'URL seule, Varnish sert la même page à tous |
| `view/frontend/web/js/tracker.js` | Lit ses attributs (`document.currentScript`), pousse `disableCookies`, `trackPageView` (ou `trackSiteSearch` sur la recherche), `enableLinkTracking`, `setTrackerUrl`, `setSiteId`, puis charge `matomo.js`. Sur la 404, titre « `404/URL = …/From = …` » (convention de Matomo, rapport *Comportement › Titres des pages*) |
| `Model/Csp/MatomoPolicyCollector.php`, `etc/di.xml` | Ajoute l'**origine configurée** à `script-src`, `connect-src` et `img-src` (vitrine en report-only, **tunnel bloquant**), seulement quand la mesure est prête. Pas de `csp_whitelist.xml` : l'adresse y serait figée |
| `Block/OptOut.php`, `view/frontend/templates/opt-out.phtml` | Module d'opposition de Matomo (`index.php?module=CoreAdminHome&action=optOutJS…`), script externe sans iframe ni inline, appelé par la page CMS `{{block class="MadameAiguille\Analytics\Block\OptOut" template="MadameAiguille_Analytics::opt-out.phtml"}}`. Mesure désactivée : une phrase le dit. Style de la case : `theme/page-cms.css` (`#matomo-opt-out`) |
| `Setup/Patch/Data/DescribeAudienceMeasurementInPrivacyPage.php` | Remplace, dans la page `confidentialite`, la seule phrase exacte « [Compléter cette section si un outil de mesure d’audience…] » de `FillLegalPages` par la sous-section « Mesure d’audience » (outil, finalité, aucun cookie, IP tronquée, 25 mois, opposition). Phrase absente : rien n'est modifié et `system.log` le signale ; texte à saisir à la main |
| `etc/adminhtml/menu.xml`, `routes.xml`, `Controller/Adminhtml/Statistics/Index.php` | *Rapports › Statistiques du site* (ressource `MadameAiguille_Analytics::statistics`) : ouvre Matomo dans un nouvel onglet (`target="_blank"`), où chacun se connecte avec son compte Matomo. Pour le rôle « Atelier », cocher **« Rapports »** et **« Statistiques du site »** dans *Système › Permissions › Rôles* (geste de Pierre). Adresse non réglée : message, puis configuration ou tableau de bord selon les droits |
| `Theme/Model/Environment/EnvironmentChecker.php` | `env:check` : **erreur** si la mesure est activée sans adresse https ou sans identifiant ; **avertissement** sur le serveur si elle est désactivée alors qu'une adresse est saisie (après la mise en service) |
| Tests | `Analytics/Test/Unit` (ViewModel, collecteur CSP, data patch) et `EnvironmentCheckerTest` |

**Opposition sans cookie de suivi** : avec `disableCookies`, `matomo.js` n'écrit aucun `_pk_*`, mais écrit quand même
`mtm_consent_removed` quand le visiteur décoche la case (code de `setCookie`, Matomo 5.14.2) : c'est le seul cookie
possible, il retient l'opposition, et la recocher le supprime. Recetté le 03/11/2026.

### Réglages sur le serveur (03/11/2026)

```bash
mage config:set madameaiguille_analytics/matomo/url https://stats.madame-aiguille.fr/
mage config:set madameaiguille_analytics/matomo/site_id 1
mage config:set madameaiguille_analytics/matomo/enabled 1
mage cache:flush
```

Couper la mesure sans déployer : `mage config:set madameaiguille_analytics/matomo/enabled 0 && mage cache:flush` (ou
*Mesure d'audience › Activer : Non*, puis vider le cache).

### Recette du 03/11/2026

- **Production** : balise rendue sur l'accueil, une catégorie, une fiche, la recherche (`data-search-keyword`,
  `data-search-count`), la 404 (`data-page="not-found"`), le panier, la page Confidentialité et le tunnel Luma ;
  mesures reçues par Matomo (`matomo.php` en 204, recherche `search=…&search_count=…`, titre `404/URL = …`) ; tunnel
  mesuré jusqu'à `/checkout/onepage/success/` (commande 10 en retrait payé sur place, **annulée** dans
  l'administration) ; visite vue dans *Visiteurs › En temps réel* depuis un téléphone.
- **Aucun cookie `_pk_*`** ni autre cookie Matomo ; opposition sur la page Confidentialité : `mtm_consent_removed`
  posé puis retiré.
- **Aucune erreur CSP** dans la console à 1440 et 390 px (vitrine report-only, tunnel bloquant) ; l'origine Matomo est
  dans `script-src`, `connect-src` et `img-src` des deux politiques.
- **Varnish intact** : accueil en HIT, HTML identique pour deux visiteurs.
- **`stats.` injoignable** : constaté en local avant la création du certificat (`ERR_SSL_UNRECOGNIZED_NAME_ALERT` sur
  `matomo.js`) : boutique, Alpine et tunnel identiques. Pas de coupure volontaire en production (elle demanderait de
  toucher nginx).
- **Administration** : section *Mesure d'audience* ouverte réellement, *Rapports › Statistiques du site* mène à la
  connexion de Matomo (local) ; rôle « Atelier » complété par Pierre.
- **Lighthouse** (`docs/audits/lighthouse.json`) : accueil 100 / 99, catégorie 100 / 99, fiche 100 / 98 (ordinateur /
  mobile), contre 100 / 99, 98 / 100, 100 / 99 au lot 8.
- **Contrôles** : 142 tests unitaires (13 nouveaux), PHPCS Magento2 sans erreur sur les fichiers du lot,
  `env:check --serveur` à 0 erreur et 0 avertissement.

### Pièges rencontrés

- **`CompositePolicyCollector` déclaré dans `etc/frontend/di.xml`** : le tableau `collectors` y **remplaçait** ceux de
  Magento au lieu de s'y ajouter. La politique de la vitrine se réduisait au seul hôte Matomo, et Hyvä basculait sur
  la version CSP d'Alpine (erreurs « Alpine is unable to interpret… »). Déclaré dans `etc/di.xml` global.
- **Code de suivi proposé par l'assistant de Matomo** : script inline (bloqué par la CSP du tunnel) et avec cookies. Ne
  pas le coller ; le module le remplace.
- **Avertissement « PHP FPM ignorera les règles .htaccess »** de la vérification système de Matomo : générique sous
  nginx ; les refus sont contrôlés de l'extérieur par la fin de `99-matomo.sh`.
- **`/console` et `/tests/`** étaient servis en texte par `location /` après la première installation : refusés depuis
  `86e10f7`.
- **Géolocalisation** : « aucune base de données trouvée » tant que le fichier DB-IP n'est pas téléchargé ; il se
  télécharge depuis la partie « mises à jour automatiques » de *Système › Géolocalisation*, puis le fournisseur
  s'active.
- **« Urgent PHP security update required »** dans le tableau de bord de Matomo : il ne lit que le numéro de version
  (8.5.4) ; le paquet Ubuntu `8.5.4-0ubuntu1.5` porte le correctif par rétroportage. Conduite à tenir :
  `guide-exploitation.md` §8.
- **Rubriques payantes** (*Formulaires*, *Cartes de chaleur*, *Enregistrement de session*, *Tests A/B*…) affichées dans
  le menu de Matomo : vitrines d'extensions non installées. Les installer ferait sortir de l'exemption CNIL.
- Les visites de Pierre (IP exclue) n'apparaissent pas dans *Visiteurs › En temps réel* : recetter depuis un téléphone en données
  mobiles.

## 31. Assistant IA des fiches produits (lot 10)

Lot ouvert et livré le 06/11/2026. Dans la fiche produit de l'administration, un panneau **« Rédiger avec l'IA »**
lit la fiche et ses photos, pose à Céline les questions qui manquent, puis propose la description courte, la
description longue en HTML, le titre et la description méta, la clé d'URL d'un produit neuf, les textes alternatifs
des photos et, si ces champs sont vides, la composition, les dimensions et l'entretien. Céline coche ce qu'elle
garde et l'insère dans le formulaire : **rien n'est enregistré sans son clic sur *Enregistrer***. La vitrine ne dépend
jamais de l'IA : un assistant coupé, sans crédit ou injoignable ne change rien à la boutique.

### Décisions (Pierre, 06/11/2026)

- **Texte par Claude Haiku 5.5** (`claude-haiku-5-5`, Anthropic), par le SDK PHP officiel `anthropic-ai/sdk` 1.6.0.
  **Modèle et effort (`medium`) fixés dans le code**, jamais en configuration : aucun réglage ne change la facture.
- **Pas de génération d'images** (environ 0,30 $ par image) : Céline garde son abonnement OpenAI pour ses mises en
  situation.
- **Page Builder retiré du champ Description**, descriptions existantes **vidées** (sans migration).
- **Céline écrit en son nom**, « je vous propose », jamais « nous » ; lecteur vouvoyé ; **ne rien inventer**.
- **Clé chiffrée en configuration**, saisie par Pierre ; seules la fiche et les réponses de Céline sont envoyées,
  **jamais une donnée client**.

### Parcours

1. **Analyser** : le navigateur envoie l'état du formulaire (y compris non enregistré) et la liste des photos de la
   galerie. Le serveur garde une liste blanche de champs (`ProductContext`), réduit les photos à 1 100 px
   (`GalleryImages`) et demande au modèle ce qu'il a compris et **dix questions au plus** (texte, choix, oui/non),
   seulement celles dont la réponse n'est pas dans la fiche.
2. **Répondre** : une question laissée vide est passée ; notes libres.
3. **Générer** : le modèle renvoie tous les champs d'un coup. Le serveur nettoie le HTML, ne garde la clé d'URL que
   pour un produit neuf et les caractéristiques que si le champ est vide.
4. **Aperçu et insertion** : une case par champ et par photo. *Insérer* remplit les champs cochés (TinyMCE compris) et
   les libellés de la galerie. Retouches : *Plus court*, *Plus chaleureux*, *Régénérer*, ou consigne libre ; chaque
   retouche est un nouvel appel sans état, avec le résultat précédent.

### Fichiers

| Fichier | Rôle |
|---|---|
| `AiAssistant/etc/adminhtml/system.xml`, `etc/config.xml`, `Model/Config.php` | *Configuration › Général › Assistant IA* (ressource `MadameAiguille_AiAssistant::config`) : activation, clé (`Encrypted`), plafond d'appels par jour (50). **Désactivé et sans clé par défaut** : ni bouton ni appel en local ou dans le build. `config.xml` déclare aussi `Encrypted` : Magento rend la clé **déjà déchiffrée** à la lecture |
| `etc/acl.xml` | `MadameAiguille_AiAssistant::assistant` (*Catalogue › Inventaire › Produits › Assistant IA des fiches produits*), à cocher dans le rôle « Atelier » |
| `Model/Claude/SdkClient.php` | Seul point de contact avec l'API : constantes `MODEL` et `EFFORT`, sorties structurées (`outputConfig` → `json_schema`), consigne en tête avec `cacheControl`, délai de 120 s et une seule nouvelle tentative, client HTTP et fabriques PSR fixés sur Guzzle. Traduit `stopReason` (`refusal`, `max_tokens`) et les erreurs de l'API en `AssistantException` au message clair |
| `Model/Claude/ClientInterface.php`, `ClientRouter.php`, `StubClient.php` | Interface doublable ; **client doublé du poste local** (réponses fixes, aucun réseau) choisi seulement en mode développeur avec la clé sentinelle `doublure-locale`. En production, impossible |
| `prompt/consigne.md`, `Model/Prompt.php` | Consigne permanente versionnée (charte, règles HTML, deux étapes, retouches). `prompt/exemple-reference.html` y est ajouté **s'il existe** : depuis le 07/11/2026, la description du cabas Adèle (ADE-FU) fournie par Pierre et Céline, passée au « je » ; la consigne interdit d'en reprendre une phrase ou un fait |
| `Model/Schema.php` | Schémas JSON imposés des deux réponses (tous champs obligatoires, chaîne vide = pas de proposition) |
| `Model/Assistant.php` | Analyse, génération et retouche : construit le message (photos numérotées puis demande JSON), consomme le plafond, journalise, relit la réponse |
| `Model/HtmlSanitizer.php` | Liste blanche `h2`, `h3`, `p`, `ul`, `li`, `strong`, `em`, `blockquote` et tableau simple (`table` › `tbody` › `tr` › `th`/`td`), **sans attribut** ; `script`, `style`, cadres, `colgroup` et `caption` retirés avec leur contenu ; `h1` ramené à `h2`, `h4` à `h6` à `h3`, `thead` rangé dans le `tbody`, texte nu rangé dans un `p` |
| `Model/ProductContext.php`, `Model/GalleryImages.php` | Champs retenus (nom, référence, catégories, type, prix, poids, série limitée, textes existants, caractéristiques) ; photos lues seulement dans `pub/media/catalog/product` et `tmp/catalog/product` (suffixe `.tmp` d'une photo pas encore enregistrée), six au plus |
| `Model/DailyQuota.php`, `Model/UsageLogger.php` | Plafond par jour (table `flag`, remis à zéro à minuit) ; journal `var/log/madameaiguille_assistant_ia.log` : date, utilisateur, action, modèle, jetons (entrée, sortie, cache lu, cache écrit), durée, issue — **jamais le contenu** |
| `Controller/Adminhtml/Assistant/{Analyser,Generer}.php` | POST seulement, clé de formulaire (CSRF natif), ACL, assistant prêt ; réponse toujours en JSON `{ok, …}`, jamais une page d'erreur ; une erreur inattendue n'est journalisée que par sa classe et sa ligne, **jamais par son message** |
| `Ui/DataProvider/Product/Form/Modifier/AiAssistant.php`, `etc/adminhtml/di.xml` | Ajoute le panneau à la section *Contenu* (`sortOrder` 5, juste au-dessus de la description), en création et en édition, si l'assistant est prêt et que le rôle a la ressource ; sinon le formulaire est celui de Magento |
| `view/adminhtml/web/js/assistant.js`, `web/template/assistant.html`, `web/css/assistant.css`, `layout/catalog_product_form.xml` | Panneau Knockout aux conventions de l'administration ; ouvre la section *Images et vidéos* avant de lire ou d'écrire les photos |
| `Setup/Patch/Data/RemovePageBuilderFromDescription.php` | `is_pagebuilder_enabled` = 0 sur `description` seul, valeurs supprimées sur toutes les vues, SKU dans `system.log` (serveur : CT-1, TC-1, TV-1 le 06/11/2026) |
| `Theme/Model/Environment/EnvironmentChecker.php` | `env:check` : **erreur** si l'assistant est activé sans clé ou sans SDK |
| `Theme/ViewModel/Product/StructuredData.php`, thème `Magento_Catalog/templates/product/view/structured-data.phtml` | JSON-LD `Product` de la fiche (sans IA) : nom, photos, description (méta, sinon accroche ; jamais le nom répété), référence, marque, prix ou fourchette, disponibilité. Rien de propre au visiteur |
| Tests | `AiAssistant/Test/Unit` (nettoyeur, client du SDK sur transport doublé, service, contexte, plafond, réglages, patch, modifier) ; `StructuredDataTest`, `EnvironmentCheckerTest` |

### Charte de rédaction

Elle vit dans `prompt/consigne.md` : la modifier, c'est changer ce que l'assistant écrit pour toutes les fiches
suivantes (commit et déploiement). Points clés : première personne, vouvoiement, vocabulaire de la couture ;
description courte d'environ 120 caractères, titre méta d'environ 60, description méta d'environ 155 ; **aucune
phrase reprise** d'un champ ou d'une fiche à l'autre, mentions communes reformulées ; **ne rien inventer** : ce que
la fiche, les réponses ou les photos ne disent pas va dans les points à confirmer, une section sans faits est
retirée, et « cousu main » ne permet aucun détail de fabrication. Pas de superlatif creux ni de promesse de santé
ou d'écologie.

**Mise en page depuis le 07/11/2026**, calquée sur la description du cabas Adèle (ADE-FU) que Pierre a retravaillée
avec Céline : de 700 à 1 100 mots pour une pièce riche, moins pour une pièce simple. Dans l'ordre : une accroche,
le récit de la pièce en deux ou trois `h3`, puis des sections `h2` (coloris s'il y en a plusieurs, encadré
`blockquote` sur la série limitée, « Pourquoi vous allez l'adorer », usage au quotidien, idée cadeau, tableau
« Caractéristiques techniques », « Entretien », « Questions fréquentes », section sur l'atelier terminée par une
invitation en gras). Trois décisions de Pierre (07/11/2026) : Céline garde le « je » (le modèle disait « nous » et
« Madame Aiguille confectionne ») ; la section sur l'atelier et l'appel final sont autorisés, réécrits pour chaque
pièce ; le tableau des caractéristiques est gardé, même s'il double en partie le bloc *Caractéristiques* de la
fiche.

### Coûts mesurés (production, 06/11/2026)

Tarif de Haiku 5.5 : 0,10 $ par million de jetons en entrée, 0,50 $ en sortie (prompts de moins de 100 000 jetons) ;
lecture du cache au dixième, écriture à 1,25 fois.

| Appel | Entrée | Sortie | Cache | Durée | Coût |
|---|---|---|---|---|---|
| Analyse (2 photos) | 3 209 | 1 525 | 3 702 lus | 8,5 s | ≈ 0,001 $ |
| Génération | 3 602 | 4 809 | 3 799 écrits | 24 s | ≈ 0,003 $ |
| Retouche | 4 735 | 4 596 | 3 799 lus | 20 s | ≈ 0,003 $ |

**Environ 0,007 $ par fiche, retouche comprise.** La réflexion du modèle compte dans la sortie. Chaque étape a son
entrée de cache (le schéma diffère), valable cinq minutes.

### Réglages sur le serveur (06/11/2026)

Clé saisie et assistant activé par Pierre dans l'administration ; plafond par défaut (50). Compte Anthropic crédité de
**5 € sans rechargement automatique ni limite mensuelle** : le crédit fait office de plafond (plusieurs centaines de
fiches) ; à zéro, le panneau affiche « crédit épuisé » et la boutique continue. Vérifié : `env:check
--serveur` à 0 erreur et 0 avertissement, « Assistant IA activé, clé présente ». Capacités lues par l'API Models
(non facturée) : modèle actif, images et sorties structurées prises en charge, 1 M de jetons en entrée et 128 000 en
sortie, aucune date de retrait. Couper l'assistant sans déployer :
`mage config:set madameaiguille_ai/assistant/enabled 0 && mage cache:flush`.

### Recette du 06/11/2026

- **Poste local** (client doublé, aucun appel réel) : configurable avec photos en édition, création simple
  (clé d'URL proposée) et configurable, cases et insertion, **rien enregistré** (base inchangée), plafond atteint,
  assistant désactivé (panneau absent), section de configuration ouverte, fiche en vitrine à 1440 et 375 px.
- **Production**, copie désactivée de CT-1 (`CT-1-1`, 404 pour les visiteurs) : analyse pertinente (rien de la
  fiche redemandé, couleurs différentes relevées entre deux photos), génération, retouche libre appliquée, insertion
  et **enregistrement vérifié en base** (HTML, accroche, méta, textes alternatifs ; copie toujours désactivée).
  **TC-1** sans enregistrement : points à confirmer présents (lot, entretien, couleurs, série), un seul fragment commun
  avec CT-1, corrigé dans la consigne (`b30163e`).
- **Rôles** : ACL de Magento interrogée sur le serveur, « Atelier » **refusé** tant que la ressource n'est pas cochée
  (panneau masqué, actions refusées) ; administrateurs autorisés.
- **Erreurs** : crédit épuisé, facturation, clé refusée, modèle retiré, limite de débit, surcharge, refus, réponse
  coupée, réponse illisible, plafond (tests du client sur transport doublé et recette du plafond dans l'écran).
  **API injoignable et crédit réel épuisé non provoqués en production** (couper le réseau du serveur ou vider le
  crédit n'est pas raisonnable) : couverts par les tests.
- **Modèle ADE-FU, essai du 07/11/2026** sur TC-1, sans aucune réponse aux questions : 467 mots, sections sans
  faits bien retirées (coloris, encadré, entretien), sept points à confirmer, aucun fait d'ADE-FU repris ; analyse
  0,002 $ et génération 0,0036 $ (6 830 jetons de sortie). Deux écarts corrigés dans la consigne : Céline nommée à
  la troisième personne (« cousus par Céline ») et une intention inventée dans la section sur l'atelier (« nés de mon
  envie de… »).
- **Résultats enrichis** (test Google, `le-coffret-tendresse.html`) : 5 éléments valides (extraits de produits,
  fiches de marchand, fil d'Ariane) ; seuls avertissements, les avis et la note moyenne, absents par choix.
- **Lighthouse** de la fiche CT-1 : 76 / 90 en performance (mobile / ordinateur), 100 ailleurs ; voir les limites.
- Contrôles : **200 tests unitaires** (58 nouveaux, dont ceux de la clé hors des journaux), PHPCS Magento2 sans erreur sur les fichiers du lot,
  `env:check --serveur` à 0 erreur et 0 avertissement.

### Limites

- **Descriptions longues** : environ quatre fois plus de texte à relire qu'avant le 07/11/2026, et un coût de
  génération qui suit (voir la recette). Plus le texte est long, plus le risque de remplissage est grand : la consigne
  retire les sections sans faits, mais la relecture des réponses de la foire aux questions et du tableau reste
  indispensable.
- **Rôle « Atelier »** : la ressource est à cocher par Pierre ; la recette avec le compte de Céline reste à faire.
- **Produit déclaré deux fois** aux moteurs : notre JSON-LD et les microdonnées `itemprop` des gabarits Hyvä (corps de
  page et prix). Les deux sont valides ; Magento ne permet pas de retirer un attribut du `body` par le layout, et les
  retirer des gabarits de prix n'apporterait rien.
- **Photos en PNG** : celles de CT-1 pèsent 2,6 Mo chacune (1 Mo à l'affichage) ; la plus grande image de la fiche
  arrive à 7,3 s sur mobile. Conseil à Céline : enregistrer ses photos **en JPEG** (guide du back-office).
- **Haiku 5.5 et la charte** : sur deux fiches, il a extrapolé des détails de fabrication et ouvert un texte par un
  intertitre ; la consigne a été resserrée. Le relire reste indispensable : c'est le rôle des points à confirmer.
- Le panneau se place **au-dessus de la description**, pas en tête de *Contenu* : la description courte garde la
  première place.

### Pièges rencontrés

- **Clé recopiée dans les journaux** : une clé contenant un caractère interdit dans un en-tête (copier-coller) fait
  lever à Guzzle une `InvalidArgumentException` dont le message **recopie la valeur de l'en-tête**. `SdkClient` la
  traduit en « clé illisible » sans transmettre l'exception d'origine, et les contrôleurs ne journalisent une erreur
  inattendue que par sa classe et sa ligne (`lot-10-cle-hors-journaux`). Constaté en local avec le bogue de double
  déchiffrement ci-dessous.
- **Clé chiffrée lue deux fois** : avec `backend_model="…Encrypted"` dans `config.xml`, `ScopeConfig` rend la valeur
  déjà déchiffrée (`MetadataConfigTypeProcessor`). La déchiffrer de nouveau produisait un en-tête `Authorization`
  invalide.
- **Le SDK 1.6 envoie la clé en `Authorization: Bearer`**, pas `x-api-key`.
- **Découverte PSR du SDK dans les tests** : l'autoloader des tests de Magento fabrique toute classe en `*Factory`
  demandée ; `php-http/discovery` y prenait une fabrique Phalcon fictive. Le client fixe Guzzle ; les tests imposent
  une stratégie Guzzle (`GuzzleOnlyStrategy`).
- **Gabarits Knockout de l'administration** : un « : » dans `translate="'…'"` fait prendre la chaîne pour un objet
  (« Failed to load the template ») ; les attributs en casse mixte (`optionsCaption`, `textInput`) arrivent en
  minuscules et sont ignorés : utiliser `data-bind`. `foreach` en attribut n'est pas converti : `<!-- ko foreach -->`.
- **`uiElement` n'a pas `observable()`** : passer par `ko.observable`.
- **Position négative** (`sortOrder` -10) : comptée depuis la fin dans les collections de composants UI.
- **Galerie produit** : widget jQuery, absent de la page tant que la section *Images et vidéos* n'est pas ouverte ;
  le panneau l'ouvre lui-même.
- **`_module.less` d'un module** : ne rejoint la feuille de l'administration qu'après une recompilation complète ;
  feuille dédiée chargée par `catalog_product_form.xml`.
- **`config:set` refuse un chemin absent de `system.xml`** : d'où la clé sentinelle du client doublé plutôt qu'un
  réglage caché.
- Une erreur dans un gestionnaire `done` de jQuery empêche le `always` suivant : l'attente est levée avant tout
  traitement de la réponse.

## 32. Corrections et contenus éditables (lot 11)

Lot ouvert le 07/11/2026 à partir de la liste de bugs et de questions de Pierre (plan v3.8, section « Lot 11 »,
`prompts/prompt-lot11.md`). Livré par pull requests séparées, chacune déployée par le workflow : **A** corrections
(#27, #31, #33), **B** option cadeau unifiée (#28, #29), **C3** rendez-vous de l'accueil (#30). **C1** (galerie
Instagram par l'API officielle) est **en service depuis le 09/11/2026** (#37, #38). C2 (histoire)
et C4 (hero) sont **abandonnés** par Pierre : contenus qui changent rarement, qu'il gère lui-même dans les blocs.

### Décisions (Pierre, 07 et 08/11/2026)

- **Option cadeau unifiée** : une seule option payante « Emballage et message cadeau » ; la cocher demande
  **De la part de**, **Pour** et le **message** (250 caractères, réglable) ; saisie **à l'étape Livraison seulement** ;
  plus de message gratuit ni d'emballage sans message ; affichée **partout** (commande, factures, avoirs, expéditions,
  emails, PDF, compte, administration).
- **« Récemment commandé »** retiré ; **région** plus jamais présélectionnée ; recherche en fondu ; lien Instagram de
  l'accueil dans un nouvel onglet.
- **Rendez-vous de l'accueil** : liste saisie dans l'administration, masquée après la date.
- **Connexion** : le tunnel garde le même reCAPTCHA v2 invisible que la connexion de la vitrine.
- **Galerie Instagram** : API officielle de Meta, synchronisation côté serveur (en attente, §23).

### A — Corrections

| # | Cause | Correction | Fichiers |
|---|---|---|---|
| A1 | Le rendu natif pose `width:75px` en ligne sur la miniature du récapitulatif ; la règle à 56 px du thème ne s'appliquait pas, le nom chevauchait l'image | décalage des détails à 91 px (75 + 16) | `checkout/web/css/source/_checkout.less` |
| A2 | `.authentication-wrapper` en `position: static` : la fenêtre « Se connecter » s'ouvrait sous le pied (2 303 px) ; et `customer/ajax/login` répondait **500** : CAPTCHA image coupé, `captcha_form_id` absent, `getCaptcha(null)` déprécié en PHP 8.5 et transformé en exception par Magento | conteneur relatif, aligné à droite sur 400 px, lien de 44 px ; identifiant absent remplacé par `''` | `_checkout.less` ; `Checkout/Plugin/Customer/TolerateMissingCaptchaFormId.php` |
| A3 | Bouton « Options cadeau » du panier (`btn` sans `btn-size-lg`) | bouton retiré avec la partie B | — |
| A4 | Barre latérale de réassort de Hyvä (`sale.reorder.sidebar`) | bloc retiré sur tout le site | `default/Magento_Theme/layout/default.xml` |
| A5 | `tax/defaults/region = 219` exposé en `checkoutConfig.defaultRegionId`, appliqué par le tunnel et l'estimateur à toute nouvelle adresse, champ masqué ; et le formulaire du compte renvoie l'ancien nom de région dans un champ caché, si bien qu'une adresse fausse ne se corrigeait pas | région par défaut ramenée à « * » (seulement si elle vaut 219) ; à l'enregistrement d'une adresse, région effacée quand elle est facultative **et** masquée pour le pays | `Theme/Setup/Patch/Data/StopPresettingTaxRegion.php` ; `Theme/Plugin/Customer/DropHiddenOptionalRegion.php` (`beforeSave` de `AddressRepositoryInterface`) |
| A6 | `#search-content` en `x-show` sans transition | fondu de 200 ms (`x-transition`), coupé par `motion-reduce` ; focus de Hyvä conservé | `default/Magento_Theme/templates/html/header.phtml` |
| A7 | Lien sans `target` ni `rel` | `_blank`, `noopener noreferrer`, « (nouvelle fenêtre) » pour les lecteurs d'écran ; pied de page déjà conforme | `default/MadameAiguille_Theme/templates/home/social.phtml` |
| A8 | Suggestions orthographiques d'OpenSearch (`catalog/search/search_suggestion_enabled`, actives par défaut) : sur un si petit catalogue, le correcteur propose des références ou des mots voisins (« adele » → « ade-v », « ade-t » ; « trousse » → « trouve ») dans la recherche rapide et dans « Vouliez-vous dire » | suggestions coupées (09/11/2026) ; la recherche rapide reprend les recherches passées qui ont abouti | `Theme/Setup/Patch/Data/DisableSearchSpellingSuggestions.php` |
| A9 | Fiche d'un configurable : aide « Choisissez une taille… » écrite en dur, fausse quand il reste une couleur à choisir ; et dans la rangée quantité + bouton alignée par le bas, l'aide de quantité sous le champ décalait le bouton de 27 px vers le bas (boîte du champ à 58 px en ordinateur, 50 px en mobile, contre 56 px pour le bouton) | l'aide, placée **sous** le bouton, nomme ce qui reste à choisir d'après les libellés vitrine (« À choisir avant l'ajout au panier : couleur et taille. », liste formée par `Intl.ListFormat`) ; rangée alignée par le haut, libellé invisible de même gabarit que « Quantité » au-dessus du bouton, boîte du champ à 56 px partout (23/11/2026) | `Theme/ViewModel/Product/ConfigurableOptions.php` ; `default/Magento_Catalog/templates/product/view/addtocart.phtml`, `quantity.phtml`, `product-info.phtml` |

Adresses existantes : **non modifiées en base**. Relevé de production du 08/11/2026 (`docs/requetes/adresses-region.php`, lecture seule, `commandes-et-deploiement.md` §7) :
19 adresses en 84350 marquées Indre-et-Loire, 2 du carnet (clients 1 et 2) et 17 de commandes de test. Celles du
carnet se corrigent en les **enregistrant** depuis le compte ou l'administration ; celles des commandes restent
dans l'historique, sans effet sur la livraison.

`env:check` contrôle désormais aussi le reCAPTCHA de la **connexion** (`customer_login`, #31).

### B — Option « Emballage et message cadeau »

**Saisie** (tunnel Luma) : la case de l'étape Livraison ouvre une carte de trois champs obligatoires avec compteur
(`MadameAiguille_Checkout/web/template/gift-wrap.html`, surchargé dans le thème du tunnel ;
`js/model/gift-wrap.js`, `js/view/gift-wrap.js`). `shipping-mixin` bloque l'étape sur une carte incomplète ;
`payload-extender-mixin` envoie trois attributs d'extension (`madameaiguille_gift_sender`, `…_recipient`,
`…_message`). La carte déjà saisie revient pré-remplie (`Model/GiftWrap/ConfigProvider`).

**Serveur** :

| Rôle | Fichier |
|---|---|
| Validation (trois champs, longueur en caractères, retours à la ligne gardés) | `Checkout/Model/GiftWrap/GiftCard.php` |
| Étape Livraison : carte enregistrée comme **message cadeau natif** du panier par `GiftMessageManager` ; option décochée → ancien message gratuit supprimé | `Checkout/Plugin/Checkout/AssignGiftWrap.php` |
| Commande : emballage sans carte complète **refusé** ; message sans emballage **retiré, sans bloquer** ; lu sur le panier (Magento_GiftMessage le recopie sur la commande dans le même événement) | `Checkout/Observer/EnforceGiftCard.php`, premier sur `sales_model_service_quote_submit_before` |
| Longueur maximale, libellé, texte | `Checkout/Model/GiftWrap/Config.php`, `etc/config.xml`, `etc/adminhtml/system.xml` ; renommage en base seulement des valeurs d'origine : `Setup/Patch/Data/RenameGiftWrapOption.php` |

`sales/gift_options/allow_order` reste à 1 : c'est lui qui autorise l'enregistrement du message natif. Le bouton du
panier est retiré par le thème (`checkout.cart.order.actions.gift_options.container`) et remplacé par une ligne
« Emballage et message cadeau : à choisir à l'étape Livraison. » tant que l'option est proposée
(`Checkout/ViewModel/Cart/GiftWrapNote.php`, `default/Magento_Checkout/templates/php-cart/gift-wrap-note.phtml`).

**Affichage** : `Checkout/Model/GiftWrap/OrderGiftCard.php` lit la carte d'une commande (titre = libellé de l'option ;
« Message cadeau » pour un ancien message gratuit) ; `Checkout/Block/Sales/GiftCard.php` retrouve la commande (donnée
`order`, bloc parent, puis registre).

| Où | Comment |
|---|---|
| Compte : commande, factures, avoirs, expéditions, impressions (connecté et invité) | `view/frontend/templates/sales/gift-card.phtml` dans les layouts `sales_order_*` / `sales_guest_*` ; la vue commande du thème appelle l'enfant `madameaiguille_gift_card` |
| Emails de facture, d'avoir, d'expédition | `view/frontend/templates/email/gift-card.phtml`, enfant du bloc racine `items` ; `Plugin/Sales/AppendGiftCardToEmail.php` l'ajoute au rendu (la directive `{{layout}}` ne rend que la racine). L'email de **commande** garde l'encart natif |
| Administration : factures, avoirs, expéditions (création et consultation) | `view/adminhtml/templates/sales/gift-card.phtml`, enfant de `order_info`. La page de la commande garde l'encart natif « Message cadeau » |
| PDF de facture, d'avoir, de bon de livraison | `Plugin/Sales/GiftCardOnPdf.php` : encart après l'en-tête de chaque document (`insertDocumentNumber`, seule méthode publique appelée par document) ; total au libellé réglé (`Model/Pdf/GiftWrapTotal.php`, `etc/pdf.xml`) |

**CGV** : l'article 4 décrit l'option (libellé validé par Céline le 08/11/2026), par
`Theme/Setup/Patch/Data/DescribeGiftOptionInTerms.php`, inséré après la phrase d'origine sur les créations épuisées et
jamais sur une page retouchée à cet endroit. Une page enregistrée depuis Page Builder range son ancien texte dans un bloc
« Code HTML », balises encodées (`&lt;p&gt;`) : c'est le cas de la CGV de production depuis le 07/11/2026, d'où
`InsertGiftOptionInPageBuilderTerms`. **Tout patch qui cherche du texte dans une page CMS doit chercher aussi cette forme.**

**Recette locale** (08/11/2026) : commande `000000028` (compte de test, retrait, paiement sur place, 70 € dont 2 €),
facture, expédition et avoir créés dans l'administration avec email ; encarts, emails rendus et trois PDF contrôlés ;
ancien message gratuit retiré sans blocage ; tunnel à 1440 et 390 px. **En production**, Pierre la recette lui-même avec Stripe en mode live (§23).

### C3 — Rendez-vous de l'atelier sur l'accueil

*Configuration › Madame Aiguille › Nouvelles de l'atelier (accueil)* : grille d'une ligne par rendez-vous (date,
jusqu'au, titre, lieu, texte). Sur l'accueil, sous le texte du bloc `home_actualities`, les rendez-vous **à venir**,
du plus proche au plus lointain, quatre au plus ; un rendez-vous disparaît le lendemain de sa fin ; sans rendez-vous,
la section reste celle du bloc.

| Rôle | Fichier |
|---|---|
| Lecture, filtre au jour du magasin, tri, limite | `Theme/Model/Home/Events.php` (`madameaiguille/home_events/list`) |
| Dates en toutes lettres (« Samedi 14 novembre », « Du 12 au 14 décembre ») | `Theme/ViewModel/Home/Events.php` |
| Bloc porteur du tag `madameaiguille_home_events` | `Theme/Block/Home/Events.php`, enfant `extra` de `home.actualities` |
| Gabarit et styles | `default/MadameAiguille_Theme/templates/home/events.phtml`, `web/tailwind/theme/page-home.css` |
| Grille d'administration | `Theme/Block/Adminhtml/Form/Field/{HomeEvents,DateColumn}.php` |
| Purge (cache applicatif, FPC, Varnish) | `Theme/Model/Home/FlushEventsCache.php`, par `Observer/RefreshHomeEvents` (enregistrement) et le cron `madameaiguille_refresh_home_events` (0 h 01) |

### C1 — Galerie Instagram synchronisée

Module **`MadameAiguille_Instagram`**. Le serveur lit les dernières publications du compte `madame.aiguille` par
l'**API Instagram officielle**, copie leurs images sur le site et les affiche dans « Instants
d'atelier ». Le navigateur des visiteuses ne contacte jamais Instagram : **aucun cookie, CSP inchangée**, seuls les liens
mènent vers les publications (nouvel onglet).

| Rôle | Fichier |
|---|---|
| Réglages : activation, **jeton chiffré** (section propre, ressource ACL `MadameAiguille_Instagram::config` hors du rôle « Atelier »), nombre de publications (4) | `etc/adminhtml/system.xml`, `etc/config.xml` (`backend_model` Encrypted : sans lui, la configuration rend le jeton chiffré), `Model/Config.php` |
| Client de l'API, erreurs sans jeton ni URL. **Deux sortes de jetons** : « IG… » (connexion Instagram) → `graph.instagram.com/me/media`, 60 jours, renouvelé ; **connexion de l'application au portefeuille** (*Facebook Login for Business*, configuration « Galerie Instagram (lecture) », seule offerte aux applications récentes, dont « Mme Aiguille ») → `graph.facebook.com/v26.0/{identifiant du compte}/media`, **sans expiration**, avec le réglage *Identifiant du compte Instagram* (#38) | `Model/Api/GraphClient.php` ; doublure locale `StubClient` (jeton `doublure-locale`, mode développeur seulement) via `ClientRouter` |
| Choix des publications (plus récentes, une image par publication : première d'un carrousel, vignette d'une vidéo), texte alternatif tiré de la légende | `Model/Feed/Selection.php` |
| Images copiées dans `pub/media/madameaiguille/instagram/`, carrées, 640 px ; WebP converti en JPEG (GD de Magento ne le lit pas) | `Model/Feed/ImageStore.php` |
| Synchronisation, liste mémorisée dans la table `flag`, purge de l'accueil si elle change ; en cas d'échec, la galerie précédente reste | `Model/Feed/{Synchronizer,Storage,FlushGalleryCache}.php`, cron `madameaiguille_instagram_sync` (toutes les 3 h, à la 17ᵉ minute) |
| Jeton « IG… » renouvelé chaque semaine (valable 60 jours) et réécrit chiffré ; jeton unifié jamais renouvelé, noté « sans expiration » | `Model/Feed/TokenRenewer.php`, cron `madameaiguille_instagram_renew_token` (3 h 23) |
| Synchronisation à la demande | `bin/magento madameaiguille:instagram:sync [--renouveler-jeton]` |
| Affichage : liste liée, introduction reprise du bloc `home_instagram` (paragraphe de classe `home-intro`, lu après le filtre des blocs CMS, qui décode l'élément « HTML Code » de Page Builder) ; **sans publication ou synchronisation coupée, le bloc `home_instagram` s'affiche comme avant** | `Block/Gallery.php` (tag `madameaiguille_home_instagram`), `ViewModel/Gallery.php`, `default/MadameAiguille_Instagram/templates/home/gallery.phtml`, `cms_index_index.xml` |
| Contrôle : activée sans jeton (erreur), jamais synchronisée ou synchronisation de plus de 24 h (avertissement), jeton non renouvelé depuis 50 jours (erreur) | `Theme/Model/Environment/EnvironmentChecker::checkInstagram` |

**Mise en service** (Pierre, après déploiement) : *Configuration › Général › Galerie Instagram* → *Synchroniser la
galerie* « Oui », coller le jeton, saisir l'**identifiant du compte** (le numéro affiché sous `madame.aiguille` dans la
section 2 de l'application Meta), enregistrer ; puis `mage madameaiguille:instagram:sync` et `mage
madameaiguille:env:check --serveur`. Le jeton n'est jamais saisi en ligne de commande ni dans le dépôt.

**Côté Meta** (09/11/2026, corrigé le 12/12/2026 après l'incident) : l'interface ne propose plus la « connexion
Instagram » seule. Le jeton est celui d'une **connexion de l'application « Mme Aiguille » au portefeuille d'entreprise**
(*Facebook Login for Business*), générée à partir d'une **configuration** qui fixe ses droits. Celle de novembre
accordait bien plus que la lecture (publicités, publication, commentaires, messages) : c'est ce jeton qui a été volé
en décembre 2026. Depuis le 12/12, la configuration **« Galerie Instagram (lecture) »** n'accorde que
`instagram_basic`, sur le seul élément *Comptes Instagram*, jeton sans expiration.

- **Regénérer** : *developers.facebook.com › Mme Aiguille › Cas d'utilisation › Gérer les messages et les contenus
  sur Instagram › Personnaliser › API setup*, configuration « Galerie Instagram (lecture) » choisie, section **2**,
  lien « Générer un token » face au compte `madame.aiguille` ; la fenêtre de connexion Meta se valide avec le compte
  qui administre le portefeuille. Copier le jeton (`EAA…`), le coller dans l'administration, puis
  `mage madameaiguille:instagram:sync`. Ne jamais élargir les droits de la configuration : la galerie ne fait que lire.
- **Révoquer** (fuite, départ, doute) : *business.facebook.com › Paramètres d'entreprise › Intégrations ›
  Applications connectées* → « Mme Aiguille » → supprimer. Meta refuse aussitôt l'ancien jeton ; en générer un
  nouveau comme ci-dessus.

Les webhooks, le contrôle app et la publication de l'application ne servent pas : l'application reste « Non
publiée ».

**Recette locale** (09/11/2026, doublure) : 4 images de 640 px copiées, accueil à 1440 px identique à l'ancienne
galerie, 390 px en deux colonnes sans débordement, repli sur le bloc quand la synchronisation est coupée, renouvellement
du jeton relevé par `env:check`. **Production** (09/11/2026) : premier essai refusé par `graph.instagram.com` (jeton de la
connexion unifiée, corrigé par #38), puis 4 publications synchronisées, images servies par le site, `env:check --serveur` à
0 erreur, 0 avertissement.

### Pièges rencontrés

- **PHP 8.5 et dépréciations** : Magento transforme toute dépréciation en exception, y compris dans son propre code
  (`array_key_exists(null, …)` du CAPTCHA). Un 500 sans trace dans `exception.log` se lit dans `system.log`.
- **Varnish après un saut d'horloge** : au redémarrage du poste, l'horloge a reculé d'une heure après le lancement de
  Varnish ; ses sondes de santé se sont figées et le site local répondait 503 avec un backend sain. Remède :
  redémarrer Varnish.
- **CSS Luma** : `setup:static-content:deploy -f` a gardé l'ancien CSS du tunnel ; supprimer
  `pub/static/frontend/MadameAiguille/checkout` et son `var/view_preprocessed` avant de redéployer (§27).
- **Message cadeau et observateurs** : `Magento_GiftMessage` recopie le message du panier sur la commande dans le même
  événement que nos observateurs ; lire le panier, pas la commande.
- **Emails** : la directive `{{layout}}` ne rend que le bloc racine du handle ; un bloc ajouté à côté ne s'affiche pas.
- **PDF** : seules les méthodes publiques se branchent ; `insertDocumentNumber` est appelée une fois par document.
- **Grilles de configuration** (`AbstractFieldArray`) : un renderer ne doit pas échapper les marqueurs `<%- _id %>`
  du gabarit ; une ligne enregistrée sans une colonne fait planter le gabarit JavaScript (« title is not defined ») et
  bloque l'enregistrement de toute la section ; `addColumn()` ne garde que `label`, `size`, `style`, `class`,
  `renderer` ; cinq colonnes ne tiennent pas dans la colonne « valeur » de la configuration.
- **Formulaire d'adresse Hyvä** : la région masquée est quand même envoyée, sous forme de texte.
- **Champ chiffré** : `backend_model` Encrypted dans `system.xml` chiffre à l'enregistrement, mais la configuration ne
  rend la valeur déchiffrée que si `config.xml` déclare aussi `backend_model` sur la valeur par défaut.
- **Meta** : l'interface change plus vite que sa documentation ; la « connexion Instagram » est fondue dans la
  « connexion unifiée », dont le jeton est **refusé par `graph.instagram.com`** (« Invalid OAuth access token - Cannot
  parse access token », premier essai de production du 09/11/2026) et s'emploie sur `graph.facebook.com` avec
  l'identifiant du compte.
- **Page Builder et lecture d'un bloc** : un bloc enregistré depuis le back-office range le HTML dans un élément
  « HTML Code » **encodé** (`&lt;p class=&quot;home-intro&quot;&gt;…`), décodé seulement par le filtre d'affichage.
  Lire `getContent()` brut ne trouve plus rien : passer par `FilterProvider::getBlockFilter()` (introduction de la
  galerie disparue après une modification de Céline, 09/11/2026). Un constructeur modifié demande
  `setup:di:compile` : `generated/metadata` fige les arguments et l'accueil répond 500.

### Recette et contrôles

- Captures avant et après, à 1440 et 390 px, en local et en production pour A1, A2, A3, A5, A7 (invité).
- Connexion depuis le tunnel avec un compte de test local ; reCAPTCHA de la fenêtre de connexion contrôlé en
  production.
- **251 tests unitaires** (275 le 09/11/2026, après la correction de l'introduction Instagram), PHPCS Magento2 sans erreur sur les fichiers des lots ; `env:check --serveur` à **0 erreur,
  0 avertissement** le 08/11/2026 (version `e5f9e71`).
