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

* **Questions rapides ou classiques** pour chaque chapitre. Les questions sont téléchargées et stockées localement.
* **Séries paramétrables** : nombre de questions, minuteur, type…
* **Scores et engagement** pour stimuler la progression.
* **Pastilles de mémorisation** pour réactiver ses souvenirs durablement (principe de mémorisation active).
* **Calcul mental** via des séries spécifiques.
* **Questions personnalisées** (fonctionnalité à venir).

## Téléchargement

L'application n’est pas encore disponible au téléchargement sur les stores. Suivez ce dépôt pour être informé des futures versions !

## Captures d’écran

_Bientôt !_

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

### Questions

[questions/](questions/) contient les fichiers YAML et leur compilateur Dart. Chaque classe possède un fichier `grade.yaml`. Chaque chapitre contient un fichier `chapter.yaml` et un fichier YAML par question. Le chapitre [Calcul littéral et équations](questions/seconde/calcul-litteral-equations/) sert d’exemple.

Pour générer l’API depuis la racine du dépôt, Dart 3.14 ou plus récent suffit.

```sh
cd questions
dart pub get
dart run bin/compile_questions.dart
```

Le compilateur régénère `docs/api/v1/`. Seuls les fichiers sources sont à versionner. L’application continue à télécharger les questions depuis [l’API publiée](https://revise.mes-cours-de-maths.fr/api/v1/).

### Publication sur GitHub Pages

Le [workflow de publication](.github/workflows/questions.yml) vérifie et compile les questions quand une modification touche `questions/`, `docs/` ou le workflow lui-même. Les pull requests vers `main` exécutent ces contrôles sans publier. Après un push sur `main` ou un lancement manuel depuis cette branche, GitHub Actions publie directement le contenu de `docs/` sur GitHub Pages.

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
