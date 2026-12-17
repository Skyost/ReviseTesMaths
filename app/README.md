[Révise tes maths](../README.md) / **Application** · [Questions](../questions/README.md) · [Site web](../website/README.md)

<img align="right" src="assets/icon/icon.png" width="82" alt="">

# L’application Flutter

Choisir sa classe, lancer une série, comprendre une erreur et savoir quand réviser à nouveau. Ce dossier contient les écrans de l’application, les générateurs d’exercices et le stockage local.

<p align="center">
  <a href="../website/public/images/screenshots/niveaux.webp"><img src="../website/public/images/screenshots/niveaux.webp" width="22%" alt="Sélection de la classe, de la sixième à la première STMG"></a>
  <a href="../website/public/images/screenshots/chapitres.webp"><img src="../website/public/images/screenshots/chapitres.webp" width="22%" alt="Révision du jour et chapitres de seconde avec leurs pastilles de mémorisation"></a>
  <a href="../website/public/images/screenshots/figure.webp"><img src="../website/public/images/screenshots/figure.webp" width="22%" alt="Lecture graphique des antécédents de zéro"></a>
  <a href="../website/public/images/screenshots/correction.webp"><img src="../website/public/images/screenshots/correction.webp" width="22%" alt="Correction détaillée du calcul d’un double produit"></a>
</p>

<p align="center">
  <a href="https://revise.mes-cours-de-maths.fr/#captures">Parcourir la galerie</a>
  · <a href="#lancer-lapplication">Lancer l’application</a>
  · <a href="tool/screenshots/README.md">Générer les captures</a>
</p>

## Lancer l’application

Utilisez **Flutter 3.50 ou plus récent** avec **Dart 3.14** au minimum. Depuis la racine du dépôt, avec un appareil connecté ou un émulateur démarré, lancez les commandes suivantes.

```sh
cd app
flutter pub get
flutter run
```

Au premier démarrage, choisissez une classe avec une connexion Internet. Une fois le téléchargement terminé, coupez la connexion et lancez une série. Vous devez pouvoir lire les figures et consulter le corrigé jusqu’à la dernière question.

> [!TIP]
> Pour actualiser les exercices, ouvrez **Paramètres → Synchroniser maintenant**. L’adresse de l’API est définie par `kApiUrl` dans [`lib/constants.dart`](lib/constants.dart). Compiler les questions en local ne change pas cette adresse.

## Où intervenir ?

[`lib/main.dart`](lib/main.dart) initialise l’application et ses routes. L’interface utilise **Forui** et les écrans observent l’état avec **Riverpod**. Sur l’appareil, une [base **Drift**](lib/model/database.dart) conserve la classe choisie, les questions, les séries personnelles et les dates de révision. Les [préférences](lib/model/preferences.dart) gardent les réglages, les statistiques et les scores.

| Pour modifier… | Commencez par… |
| --- | --- |
| L’accueil et le choix de la classe | [Accueil](lib/pages/home.dart) · [Classes](lib/pages/grades.dart) |
| Le téléchargement et le stockage d’une classe | [Synchronisation](lib/model/pedagogy/grade.dart) · [Base de questions](lib/model/pedagogy/questions/database.dart) |
| La composition d’une série et la vérification des réponses | [Tirage](lib/model/pedagogy/questions/pool.dart) · [Réponses](lib/model/pedagogy/questions/context.dart) |
| L’affichage des énoncés, des figures et des corrections | [Composants](lib/widgets/questions/) · [Déroulement de la série](lib/pages/questions/) |
| Le calcul mental et les automatismes | [Calcul mental](lib/model/pedagogy/questions/mental_calculation/question.dart) · [Automatismes](lib/model/pedagogy/questions/fluency.dart) |
| Les séries écrites par l’élève | [Éditeur](lib/pages/custom_questions/) · [Données locales](lib/model/custom_questions/) |
| Les pastilles, les scores et les notifications | [Mémorisation](lib/model/memorization_level/) · [Scores](lib/model/scores/) · [Rappels](lib/model/reminders/) |

Les [questions des chapitres, les automatismes et le calcul mental](../questions/README.md) viennent du dépôt et partagent le même format YAML. L’application lit les questions avec [le modèle partagé](../questions/lib/question.dart), celui qui sert aussi au compilateur pour les vérifier, et évalue leurs données variables avec [le moteur du dépôt de questions](../questions/lib/template.dart). Pour le calcul mental, elle transmet les réglages de l’élève, comme la taille des nombres, aux paramètres des exercices.

## Révision du jour

Lorsque les pastilles sont activées, **Révision du jour** apparaît sur l’accueil dès qu’un chapitre est à revoir. Le [tirage](lib/model/pedagogy/questions/daily_revision.dart) répartit dix questions entre les chapitres à pastille rouge, sans doublons. Au-delà de dix chapitres, il propose une question par chapitre. Le bilan compte pour une seule série et chaque chapitre reçoit sa propre date de révision.

## Sauvegarder et partager

- Pour partager une série seule, ouvrez **Questions personnalisées**, choisissez la série puis **Exporter la série**. Le fichier contient les questions et leurs corrections, sans vos scores.
- Pour sauvegarder vos données, ouvrez **Paramètres → Mes données → Exporter mes données**. Conservez le fichier JSON dans un emplacement de confiance. Il est lisible en clair.
- Sur l’appareil de destination, choisissez **Paramètres → Mes données → Importer un fichier**. Une série s’ajoute à celles qui existent déjà. Une sauvegarde complète remplace les séries, les scores, les échéances de toutes les classes et les réglages après confirmation. La classe téléchargée et l’activation des notifications restent propres à l’appareil.

Le [format de sauvegarde](lib/model/backup.dart) accepte les fichiers de l’application jusqu’à 16 Mio. Les exercices du dépôt se téléchargent séparément en choisissant la classe.

## Vérifier une modification

Les commandes suivantes partent de `app/`.

```sh
flutter analyze
flutter test
```

Pour cibler un comportement, sélectionnez les fichiers correspondants.

```sh
# Tirage, affichage et correction d’une série
flutter test test/question_pool_test.dart test/questions_test.dart

# Calcul mental et automatismes
flutter test test/practice_test.dart test/practice_widgets_test.dart

# Séries personnelles, stockage et édition
flutter test test/custom_questions_test.dart test/custom_question_editor_test.dart

# Révision du jour et sauvegardes
flutter test test/daily_revision_test.dart test/backup_test.dart
```

### Tester les exercices du dépôt

Le [workflow de test Flutter](../.github/workflows/app.yml) compile la banque avant de lancer l’analyse et les tests pour chaque modification de l’application ou des questions. En local, le test de la banque lit les fichiers JSON compilés. Il ignore les classes si l’index manque. Pour vérifier une modification des YAML ou des SVG, recompilez la banque avant de relancer le test.

```sh
(cd ../questions && dart pub get --enforce-lockfile && dart run bin/compile_questions.dart)
flutter test test/question_bank_test.dart
```

### Mettre à jour les fichiers Drift

Les fichiers `database.g.dart` sont versionnés. Chaque domaine déclare ses tables et un accesseur, réunis dans `AppDatabase`. Après une modification des tables ou des requêtes Drift, régénérez-les avec `dart run build_runner build` et vérifiez leur diff avec celui des sources.

## Préparer les visuels et la publication

**Captures d’écran.** Le [générateur](tool/screenshots/README.md) utilise les écrans Flutter et les questions locales, sans émulateur. Pour refaire uniquement le bilan sur iPhone en thème sombre, lancez la commande suivante.

```sh
dart run tool/screenshots/screenshots.dart --format iphone --theme dark --scene 07-score
```

Sans options, la commande produit les huit scènes sur quatre formats, en clair et en sombre, ainsi que l’icône et la bannière Google Play. Ouvrez `build/screenshots/index.html` pour comparer les captures brutes et les visuels légendés.

**Fiches des boutiques.** Les textes français sont dans [Google Play](play/metadata/fr-FR/) et [App Store](ios/metadata/fr-FR/). Les [instructions pour App Review](ios/metadata/review_notes.txt) décrivent le parcours sans compte. Renseignez les coordonnées privées directement dans la console.

| Boutique | Dossiers à utiliser dans `build/screenshots/store/` |
| --- | --- |
| Google Play | `phone/light/` pour les téléphones, `tablet/light/` pour les tablettes de 7 et 10 pouces, `icon.png` et `feature_graphic.png` |
| App Store | `iphone/light/` et `ipad/light/` |

Pour les deux fiches, choisissez la catégorie **Éducation** et utilisez le [site de l’application](https://revise.mes-cours-de-maths.fr/), la [page d’assistance](https://skyost.eu/fr/#contact) et la [politique de confidentialité](https://revise.mes-cours-de-maths.fr/confidentialite/).

Avant publication, vérifiez les déclarations de confidentialité dans chaque console. L’application fonctionne sans compte ni publicité. Les séries et les scores restent sur l’appareil, sauf export à l’initiative de l’élève. Les rappels sont locaux. Les téléchargements de classes et les synchronisations utilisent l’API du site, dont les hébergeurs peuvent conserver des journaux techniques.

**Icônes.** Les commandes en tête de [`flutter_launcher_icons.yaml`](flutter_launcher_icons.yaml) partent du [logo du projet](../logo.svg). Les illustrations SVG de l’interface sont compilées avec `vector_graphics_compiler` selon les règles de [`pubspec.yaml`](pubspec.yaml).

**Android.** Le [projet Gradle](android/app/build.gradle.kts) utilise le SDK Android 37. Pour signer une version de publication, renseignez `storeFile`, `storePassword`, `keyAlias` et `keyPassword` dans `android/key.properties`. Gardez ce fichier et la clé hors du dépôt. Sans ce fichier, Gradle utilise la clé de débogage, y compris en mode `release`.
