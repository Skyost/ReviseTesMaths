# Captures de Révise tes maths !

Depuis la racine du dépôt, ces commandes génèrent les captures et les visuels des stores.

```sh
cd app
flutter pub get
dart run tool/screenshots/screenshots.dart
```

Ouvrez la galerie locale `app/build/screenshots/index.html` pour comparer les visuels et accéder aux PNG bruts. Le générateur utilise les tests de widgets de Flutter. Il fonctionne sans émulateur, sans écran et sans compte. Une fois les dépendances installées, il lit directement les fichiers de [questions](../../../questions/) du dépôt. La compilation de l’API du site est indépendante.

## Sélectionner des captures

Les exemples suivants s’exécutent depuis `app/`.

```sh
# Toutes les scènes Android en thème clair sur téléphone
dart run tool/screenshots/screenshots.dart --format phone --theme light

# Une capture brute, sans cadre ni légende
dart run tool/screenshots/screenshots.dart --format iphone --theme dark --scene 02-figure --capture-only

# Refaire uniquement son habillage à partir de la capture précédente
dart run tool/screenshots/screenshots.dart --format iphone --theme dark --scene 02-figure --compose-only

# Produire les deux visuels Google Play dans un autre dossier
dart run tool/screenshots/screenshots.dart --format play --output build/play

# Afficher toutes les options et tous les identifiants
dart run tool/screenshots/screenshots.dart --help
```

Les chemins relatifs de `--output` partent de `app/`. Chaque exécution remplace les images sélectionnées et conserve les autres. La galerie et le manifeste correspondent à la dernière sélection réussie. Utilisez des dossiers distincts pour conserver plusieurs versions.

Après une modification d’écran, de données ou de taille d’appareil, refaites la capture. Pour changer le texte, les couleurs ou les cadres, `--compose-only` réutilise les PNG du même dossier et signale les captures manquantes ou de taille incorrecte.

## Fichiers produits

La génération complète couvre huit scènes, quatre appareils et les deux thèmes, soit **64 captures brutes et 64 visuels légendés**. Elle ajoute la bannière et l’icône de Google Play. Le répertoire par défaut est ignoré par Git.

```text
app/build/screenshots/
  index.html
  manifest.json
  sources/phone/light/01-home.png
  store/phone/light/01-home.png
  store/feature_graphic.png
  store/icon.png
```

| Format | Capture Flutter en pixels | Visuel en pixels |
| --- | --- | --- |
| `phone` | 1170 × 2532 | 1080 × 1920 |
| `tablet` | 1600 × 2560 | 1600 × 2560 |
| `iphone` | 1290 × 2796 | 1290 × 2796 |
| `ipad` | 2064 × 2752 | 2064 × 2752 |
| `play` | Sans capture | 1024 × 500 et 512 × 512 |

Les captures brutes montrent l’interface Flutter. Le cadre et les barres système sont dessinés lors de la composition. Les PNG du dossier `store/` sont en RVB sans canal alpha. Les visuels Google Play communs se régénèrent avec `--format play` ou lors d’une exécution complète.

## Modifier le contenu

Après une modification de la banque, exécutez `flutter test test/screenshots_test.dart` depuis `app/`. Le test prépare chaque scène et vérifie que les réponses de démonstration correspondent toujours au corrigé. Pour renouveler la galerie publique, suivez les [instructions du site](../../../website/README.md#renouveler-les-captures).

- [campaign.dart](campaign.dart) définit les formats, les identifiants et les deux lignes de chaque titre.
- [demo.dart](demo.dart) prépare les classes, les exercices, les dates et les scores fictifs. L’ordre des réponses est fixé pour reproduire une même capture.
- [capture.dart](capture.dart) charge les polices et manipule les écrans de l’application. Les interactions ne modifient aucune progression enregistrée.
- [artwork.dart](artwork.dart) dessine les compositions avec la police Luckiest Guy de l’application et les couleurs du logo.
- [gallery.dart](gallery.dart) vérifie les dimensions et écrit la galerie et le manifeste.

Les fichiers de `assets/` servent exclusivement au générateur. L’icône est une version PNG du [logo racine](../../../logo.svg). Pour la régénérer depuis `app/` avec librsvg, exécutez `rsvg-convert -w 512 -h 512 -o tool/screenshots/assets/logo.png ../logo.svg`.

Le fichier `emoji.ttf` contient les trois glyphes de score et de bilan de Noto Color Emoji, sous [licence SIL OFL 1.1](assets/OFL.txt). Pour reproduire cet extrait avec HarfBuzz, utilisez `hb-subset Noto-COLRv1.ttf --unicodes=1F44F,1F525,1F60E --output-file=tool/screenshots/assets/emoji.ttf`. Ces deux outils servent à renouveler les ressources et ne sont pas requis pour les captures.
