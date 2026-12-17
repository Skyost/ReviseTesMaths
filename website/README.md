[Révise tes maths](../README.md) / [Application](../app/README.md) · [Questions](../questions/README.md) · **Site web**

<img align="right" src="public/images/icone.png" width="82" alt="">

# Le site de Révise tes maths

[**Visiter le site**](https://revise.mes-cours-de-maths.fr/) · [Galerie](https://revise.mes-cours-de-maths.fr/#captures) · [Mini-quiz](https://revise.mes-cours-de-maths.fr/#quiz) · [API des classes](https://revise.mes-cours-de-maths.fr/api/v1/index.json)

Le site présente l’application et propose trois questions à essayer dans le navigateur. Le même domaine sert les fichiers JSON que l’application télécharge pour les révisions hors ligne.

[![Publication du site et des questions](https://github.com/Skyost/ReviseTesMaths/actions/workflows/website.yml/badge.svg?branch=main)](https://github.com/Skyost/ReviseTesMaths/actions/workflows/website.yml)

## Lancer le site

Utilisez **Node.js 24** (à partir de 24.15) et **pnpm 12.28.0** pour suivre la configuration de GitHub Actions. Les autres versions compatibles de Node.js figurent dans [`package.json`](package.json).

Depuis la racine du dépôt, lancez le serveur de développement.

```sh
cd website
pnpm install --frozen-lockfile
pnpm dev
```

Ouvrez l’adresse affichée par Nuxt, généralement [localhost:3000](http://localhost:3000/). Gardez le dossier [`questions/`](../questions/README.md) à côté de `website/`, même si vous travaillez uniquement sur le site.

## Les deux chemins d’une question

| | Mini-quiz du site | Banque de l’application |
| --- | --- | --- |
| Source | Trois exercices sélectionnés dans [`data/quiz.ts`](data/quiz.ts) | Tous les exercices des dossiers [`questions/donnees/classes/`](../questions/donnees/classes/) et [`questions/donnees/entrainement/`](../questions/donnees/entrainement/) |
| Lecture | Nuxt lit les YAML au chargement de sa configuration | Le [compilateur Dart](../questions/bin/compile_questions.dart) génère les fichiers JSON |
| Résultat | [Quiz interactif](app/components/MiniQuiz.vue) intégré à la page d’accueil | `public/api/v1/`, copié dans le site statique |
| Après modification | Relancez `pnpm dev` ou `pnpm generate` | Recompilez les questions avant de générer le site |

### Changer un exercice du mini-quiz

1. Choisissez une question `choice` avec **une seule bonne réponse**, comme [cet exercice sur les durées](../questions/donnees/classes/sixieme/espace-temps/27.yaml). L’énoncé, les propositions et le corrigé doivent se lire sans figure ni moteur de formules. Le site retire les délimiteurs `$` autour des nombres.
2. Dans [`data/quiz.ts`](data/quiz.ts), remplacez une entrée de `examples` par son chemin relatif à `questions/donnees/classes/`, sans extension. Par exemple, `sixieme/espace-temps/27`.
3. Vérifiez la correction, le score et le bouton pour recommencer. Adaptez les [tests du quiz](tests/website.spec.ts) si les réponses attendues ont changé.

### Servir aussi l’API en local

Le site et le mini-quiz fonctionnent avec Node.js et pnpm seuls. Pour reproduire la publication complète, installez aussi **Dart 3.14 ou plus récent**. Depuis `website/`, exécutez ce bloc dans un second terminal.

```sh
(
  cd ../questions &&
  dart pub get --enforce-lockfile &&
  dart analyze --fatal-infos &&
  dart run bin/compile_questions.dart
)
```

Avec le serveur de développement en cours d’exécution, ouvrez [l’index local](http://localhost:3000/api/v1/index.json) ou [la classe de sixième](http://localhost:3000/api/v1/sixieme/bundle.json). Le dossier `public/api/` est généré et ignoré par Git.

## Modifier une page

| Élément | Sources |
| --- | --- |
| Présentation et FAQ | [Accueil](app/pages/index.vue) · [En-tête de la page](app/components/HomeHero.vue) · [Fonctionnalités](app/site/features.ts) · [Questions fréquentes](app/site/faq.ts) et [leur affichage](app/components/AppFaq.vue) · [Téléchargement](app/components/AppDownload.vue) |
| Captures et annotations | [Galerie](app/components/AppGallery.vue) · [Écrans, textes et coordonnées](app/site/screens.ts) · [Affichage d’un écran](app/components/GalleryScreen.vue) |
| Navigation et mentions | [Menu](app/components/SiteHeader.vue) · [Pied de page](app/components/SiteFooter.vue) · [Confidentialité](app/pages/confidentialite.vue) · [Conditions](app/pages/conditions.vue) · [Mise en page commune](app/components/LegalPage.vue) |
| Couleurs, polices et icônes | [Couleurs, ombres, polices et espacements](app/assets/_tokens.scss) · [Tailles d’écran](app/assets/_breakpoints.scss) · [Styles de base](app/assets/_base.scss) · [Boutons et classes communes](app/assets/_components.scss) · [Configuration Nuxt](nuxt.config.ts) · [Licences](public/licenses/) |
| Nom du site, description, liens publics et ancres des sections | [Métadonnées du site](app/site/meta.ts) |

Les nombres de questions et de chapitres, ainsi que la liste des classes, sont calculés au build par [`data/bank.ts`](data/bank.ts) à partir des fichiers YAML. Les images de partage de `public/images/social/` contiennent aussi le nombre de questions. Après un ajout ou une suppression de questions, régénérez-les avec `pnpm social`. Le [générateur](scripts/social/generate.ts) écrit le texte sous le titre, sur les fonds du même dossier. Pour une page légale, changez la date `updated` à chaque modification du texte.

### Renouveler les captures

Depuis `website/`, utilisez le [générateur Flutter](../app/tool/screenshots/README.md) puis ImageMagick pour convertir les six écrans en WebP. La galerie affiche les captures brutes au format 1 170 × 2 412 pixels.

```sh
(cd ../app && flutter pub get && dart run tool/screenshots/screenshots.dart --format phone --theme light --capture-only)

for image in 08-grades:niveaux 01-home:chapitres 02-figure:figure 07-score:bilan 06-correction:correction 04-mental:mental; do
  magick "../app/build/screenshots/sources/phone/light/${image%:*}.png" \
    -crop 1170x2412+0+0 +repage -quality 90 "public/images/screenshots/${image#*:}.webp"
done
```

Les annotations de la galerie ciblent des points de l’écran en pourcentage de sa largeur et de sa hauteur. Après avoir remplacé une capture, vérifiez la position des flèches sur ordinateur et la lisibilité des notes sur téléphone.

## Vérifier la version statique

Depuis `website/`, lancez les contrôles sur le site généré.

```sh
pnpm lint
pnpm typecheck
pnpm generate
pnpm exec playwright install chromium
pnpm test
```

[Playwright](playwright.config.ts) démarre son propre serveur sur le port `4398`. Les [tests](tests/website.spec.ts) parcourent notamment la galerie, le mini-quiz et les pages légales. Ils vérifient aussi le chargement local des polices et des images.

> [!TIP]
> `pnpm preview` sert les fichiers de `.output/public/`. Si une modification apparaît en développement mais pas dans la prévisualisation, relancez `pnpm generate` avant de refaire le test.

## Publication sur GitHub Pages

Le [workflow GitHub Actions](../.github/workflows/website.yml) surveille `questions/`, `website/` et le fichier du workflow.

- **Pull request vers `main`** — compilation des questions, vérification du site, génération statique et tests Playwright.
- **Push sur `main` ou lancement manuel depuis `main`** — après ces contrôles, publication de `website/.output/public/` sur GitHub Pages.

Avant la publication, le workflow compare les deux copies de l’API et vérifie [`CNAME`](public/CNAME) et [`.nojekyll`](public/.nojekyll). La source Pages du dépôt est **GitHub Actions**. Le domaine personnalisé est `revise.mes-cours-de-maths.fr`.
