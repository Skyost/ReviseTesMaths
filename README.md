<div align="center">
  <img src="https://raw.githubusercontent.com/Skyost/ReviseTesMaths/refs/heads/main/logo.svg" alt="Logo" width="120" height="120">

  <h3 align="center">Révise tes maths</h3>

  <p align="center">
    Et plus vite que ça !
    <br />
    <a href="#téléchargement"><strong>Télécharger »</strong></a>
    <br />
    <br />
    <a href="https://revise.mes-cours-de-maths.fr">Site web</a>
    ·
    <a href="https://github.com/Skyost/ReviseTesMaths/issues">Suivi de bugs</a>
    ·
    <a href="https://github.com/Skyost/ReviseTesMaths/#contribuer">Contribuer</a>
  </p>
</div>

![GitHub License](https://img.shields.io/github/license/Skyost/ReviseTesMaths)
![GitHub top language](https://img.shields.io/github/languages/top/Skyost/ReviseTesMaths)
![GitHub Repo stars](https://img.shields.io/github/stars/Skyost/ReviseTesMaths)

## Fonctionnalités principales

* **3 200 questions corrigées** réparties entre les 80 chapitres de [mes-cours-de-maths.fr](https://mes-cours-de-maths.fr/), de la sixième à la première STMG.
* **Révisions hors ligne** avec les questions, les tableaux et les figures de la classe choisie. Les questions peuvent être mises à jour automatiquement ou depuis les paramètres.
* **Séries paramétrables** avec choix du nombre de questions, du type de série et du chronomètre.
* **Scores et engagement** pour stimuler la progression.
* **Pastilles de mémorisation** pour réactiver ses souvenirs durablement (principe de mémorisation active).
* **Rappels de révision** facultatifs, par notification locale à l'heure choisie, quand un chapitre est à réviser (Android, iOS et macOS).
* **Calcul mental** avec choix des opérations, de la taille des nombres, des décimaux, des nombres négatifs et des calculs enchaînés.
* **Automatismes** de la sixième à la terminale, avec des questions générées localement et des corrigés détaillés.
* **Questions personnalisées** : chacun peut écrire ses propres séries (choix, réponse à saisir, vrai ou faux, associations), avec formules et correction, et s'y entraîner hors ligne.

## Téléchargement

**Bientôt disponible !** En attendant la sortie sur les stores, vous pouvez [essayer le mini-quiz](https://revise.mes-cours-de-maths.fr/#quiz), suivre les [versions GitHub](https://github.com/Skyost/ReviseTesMaths/releases) et consulter le [code source](app/).

## Captures d’écran

[Parcourir les captures de l’application](https://revise.mes-cours-de-maths.fr/#captures).

Depuis `app/`, lancez `dart run tool/screenshots/screenshots.dart` après `flutter pub get`. Ouvrez ensuite `build/screenshots/index.html` pour parcourir les captures brutes et les visuels des stores. Le [guide du générateur](app/tool/screenshots/README.md) détaille les scènes, les formats et les thèmes disponibles.

## Technologies utilisées

* **Flutter / Dart** pour le développement multiplateforme.
* **Drift** en tant que base de données locale pour stocker les questions.
* **Forui** pour l'interface.
* **Riverpod** pour la gestion des états.

Voir [app/pubspec.yaml](app/pubspec.yaml) pour la liste complète des dépendances de l’application.

## Développement

### Application

Le projet Flutter se trouve dans [app/](app/). Depuis la racine du dépôt, avec Flutter 3.50 ou plus récent, lancez les commandes suivantes.

```sh
cd app
flutter pub get
flutter run
```

Les commandes `flutter analyze` et `flutter test` s’exécutent aussi dans ce répertoire.

Les builds Android de publication sont signés avec la clé décrite dans `app/android/key.properties` (`storeFile`, `storePassword`, `keyAlias` et `keyPassword`). Ce fichier n'est pas versionné. En son absence, la clé de debug est utilisée.

Les icônes de l'application sont générées à partir de [logo.svg](logo.svg). La procédure est décrite en tête de [app/flutter_launcher_icons.yaml](app/flutter_launcher_icons.yaml).

### Questions

[questions/](questions/) contient les fichiers YAML et leur compilateur Dart. Chaque classe possède un fichier `grade.yaml`. Chaque chapitre contient un fichier `chapter.yaml` et un fichier YAML par question. Le chapitre [Calcul littéral et équations](questions/seconde/calcul-litteral-equations/) sert d’exemple.

Le champ facultatif `order` de `grade.yaml` et de `chapter.yaml` permet de reprendre la progression du cours. Les questions rapides (`category: quick`) portent sur le cours et ses applications immédiates. Les questions normales (`category: normal`) demandent davantage de raisonnement. Chaque chapitre comprend 30 questions rapides et 10 questions normales. Une série mixte de 10 questions en propose 5 de chaque catégorie.

Le champ `explanation` donne la correction de chaque question. On peut y rappeler une définition, détailler un calcul ou justifier une réponse à l'aide d'une propriété. Les propositions étant mélangées, désigner chacune par son contenu et éviter les renvois à sa position.

| Type | Réponse attendue |
| --- | --- |
| `choice` | `choices` contient les propositions. `answers` donne les numéros des bonnes réponses à partir de 1. Une seule bonne réponse entraîne un choix unique. |
| `choice` avec `fillBlank: true` | La proposition choisie complète un trou marqué par `…` dans une phrase ou `\dots` dans une formule. |
| `association` | `associations` relie chaque élément à une réponse distincte. |
| `input` | `answer` contient la réponse à saisir. Pour un nombre, l’application accepte la virgule, le point et les fractions équivalentes. Utiliser `decimalOnly: true` si l’élève doit donner une écriture décimale. |
| `yesNo` | `answer` vaut `true` ou `false`. |

On écrit les formules entre deux signes `$`. Pour faire varier les données, indiquer `version: 2` et utiliser par exemple `{{randint(2, 9)}}` dans l'énoncé. Les deux bornes sont incluses. On retrouve le premier tirage avec `{{mustaches[0]}}` dans les propositions, la réponse ou la correction. Un troisième argument `mustaches` exclut les valeurs déjà tirées.

Pour ajouter une figure, placer un fichier SVG dans le dossier du chapitre et renseigner le champ `figure` comme dans [cet exercice de troisième](questions/troisieme/fonctions/29.yaml).

```yaml
figure:
  file: antecedents.svg
  description: Les points (−5 ; 2), (−3 ; 0), (−2 ; −2), (0 ; 2), (2 ; 2), (4 ; 0) et (5 ; −2) sont reliés par des segments.
```

Utiliser un nom de fichier en minuscules sans accents ni espaces, avec des chiffres, des tirets ou des tirets bas si nécessaire. Décrire les données utiles à l'élève dans `description` pour qu'il puisse aussi les retrouver avec un lecteur d'écran. Le compilateur intègre la figure au téléchargement de la classe et attribue automatiquement la version 3 à la question. Elle reste consultable et agrandissable hors ligne, y compris dans la correction.

Pour générer l’API depuis la racine du dépôt, Dart 3.14 ou plus récent suffit.

```sh
cd questions
dart pub get
dart run bin/compile_questions.dart
```

Le compilateur régénère `website/public/api/v1/`. Il conserve les fichiers individuels et regroupe également les chapitres et leurs questions dans un fichier `bundle.json` par classe. Seuls les fichiers sources sont à versionner. L’application continue à télécharger les questions depuis [l’API publiée](https://revise.mes-cours-de-maths.fr/api/v1/index.json).

Après compilation, la commande `flutter test test/question_bank_test.dart` depuis `app/` vérifie le nombre de questions par chapitre, leur stockage, la présence des corrections, la correspondance des réponses après mélange, la lecture des formules LaTeX et le décodage des figures.

### Site web

Le [site de présentation](https://revise.mes-cours-de-maths.fr/) se trouve dans [website/](website/). Il utilise Nuxt, TypeScript et SCSS. Les polices et les icônes sont intégrées à la génération avec `@nuxt/fonts` et `@nuxt/icon`. Depuis la racine du dépôt, avec Node.js 24 et pnpm, lancez les commandes suivantes.

```sh
cd website
pnpm install --frozen-lockfile
pnpm dev
```

Le [mini-quiz](website/data/quiz.ts) lit trois questions directement dans les fichiers YAML. Pour servir également l’API en local, compilez les questions avant de générer le site. Depuis `website/`, vérifiez la version statique avec les commandes suivantes.

```sh
pnpm lint
pnpm typecheck
pnpm generate
pnpm exec playwright install chromium
pnpm test
```

### Publication sur GitHub Pages

Le [workflow de publication](.github/workflows/website.yml) compile les questions, vérifie le site et lance les tests Playwright quand une modification touche `questions/`, `website/` ou le workflow lui-même. Les pull requests vers `main` exécutent ces contrôles sans publier. Après un push sur `main` ou un lancement manuel depuis cette branche, GitHub Actions publie `website/.output/public/` sur GitHub Pages. Le site et l’API sont ainsi déployés ensemble, en conservant les URL sous `/api/v1/`.

Dans les paramètres du dépôt, sélectionnez **GitHub Actions** sous **Settings → Pages → Build and deployment → Source** et conservez le domaine personnalisé `revise.mes-cours-de-maths.fr`.

## Contribuer

### Bugs et améliorations

Les contributions sont les bienvenues ! N’hésitez pas à [ouvrir une issue](https://github.com/Skyost/ReviseTesMaths/issues) pour suggérer une amélioration ou signaler un bug.

### Soutenir le projet

Si vous aimez ce projet et souhaitez soutenir son développement, vous pouvez faire un don via :

* [PayPal](http://paypal.me/Skyost).
* [Ko-fi](https://ko-fi.com/Skyost).
* [GitHub Sponsors](https://github.com/sponsors/Skyost).

Merci pour votre soutien !

Un petit message de soutien est bien sûr aussi tout aussi apprécié.

## Licence

Ce projet est disponible sous licence **GNU GPL v3**, voir le fichier [LICENSE](LICENSE) pour plus de détails.
