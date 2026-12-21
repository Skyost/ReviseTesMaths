[Révise tes maths](../README.md) / [Application](../app/README.md) · **Questions** · [Site web](../website/README.md)

<img align="right" src="../app/assets/images/neo-brutalism/checkmark.svg" width="92" alt="">

# La banque de questions

**Plus de 3 000 questions corrigées · environ 80 chapitres · 6 classes**

Chaque exercice tient dans un fichier YAML. Pour corriger un énoncé ou expliquer une étape de calcul, retrouvez le chapitre et modifiez ce fichier.

[Écrire une question](#écrire-une-question) · [Faire varier les nombres](#faire-varier-les-nombres) · [Ajouter une figure](#ajouter-une-figure) · [Compiler et vérifier](#compiler-et-vérifier)

## Trouver un chapitre

| Classe | Chapitres | Questions | Exemple |
| --- | ---: | ---: | --- |
| [Sixième](donnees/classes/sixieme/) | 16 | 640 | [Calculer une heure d’arrivée](donnees/classes/sixieme/espace-temps/27.yaml) |
| [Cinquième](donnees/classes/cinquieme/) | 14 | 560 | [Évaluer une expression](donnees/classes/cinquieme/calcul-litteral/15.yaml) |
| [Quatrième](donnees/classes/quatrieme/) | 10 | 400 | [Associer fractions et pourcentages](donnees/classes/quatrieme/probabilites/15.yaml) |
| [Troisième](donnees/classes/troisieme/) | 11 | 440 | [Lire des antécédents sur un graphique](donnees/classes/troisieme/fonctions/29.yaml) |
| [Seconde](donnees/classes/seconde/) | 17 | 682 | [Factoriser une expression](donnees/classes/seconde/calcul-litteral-equations/1.yaml) |
| [Première STMG](donnees/classes/premiere-stmg/) | 13 | 528 | [Compenser une hausse de prix](donnees/classes/premiere-stmg/proportions-evolutions/27.yaml) |

Les exercices sont rangés dans [`donnees/`](donnees/). Les chapitres sont dans [`classes/`](donnees/classes/), avec un dossier par classe. Les exercices proposés à toutes les classes, les [automatismes](donnees/entrainement/automatismes/) et le [calcul mental](donnees/entrainement/calcul-mental/), sont dans [`entrainement/`](donnees/entrainement/). Le reste de `questions/` contient le moteur et le compilateur.

Pour retrouver une question à partir d’une capture, cherchez quelques mots de l’énoncé dans le dossier de la classe. Si les nombres changent, choisissez un extrait sans valeur numérique.

Le chapitre [Calcul littéral et équations](donnees/classes/seconde/calcul-litteral-equations/) illustre l’organisation des sources.

```text
donnees/classes/seconde/
├── grade.yaml                       Classe, nom abrégé et ordre
└── calcul-litteral-equations/
    ├── chapter.yaml                 Chapitre, icône et ordre
    ├── 1.yaml                       Question rapide
    └── normal-01.yaml               Question normale
```

Les noms des dossiers et des fichiers servent d’identifiants dans l’API. Conservez-les quand vous corrigez un exercice. Pour une nouvelle question, choisissez un nom libre et évitez `index.yaml`, réservé au compilateur. Le champ facultatif `order` de [`grade.yaml`](donnees/classes/seconde/grade.yaml) et de [`chapter.yaml`](donnees/classes/seconde/calcul-litteral-equations/chapter.yaml) fixe l’ordre d’affichage.

## Écrire une question

Voici [une question de quatrième](donnees/classes/quatrieme/nombres-relatifs/10.yaml) sur le signe d’un produit.

```yaml
category: quick
type: choice
text: Quel est le signe d'un produit de cinq facteurs strictement négatifs ?
choices:
  - Négatif
  - Positif
  - Nul
answers:
  - 1
explanation: On peut regrouper quatre des facteurs négatifs deux par deux. Il reste alors un facteur négatif, donc le produit est négatif.
```

- **Catégorie.** Une question `quick` vérifie le cours ou une application immédiate. Une question `normal` demande davantage de raisonnement. Un chapitre contient généralement une trentaine de questions rapides et une dizaine de questions normales. Une série mixte de dix questions en tire cinq de chaque catégorie.
- **Énoncé.** Écrivez les formules en LaTeX entre deux signes `$`. En YAML, les guillemets simples préservent les barres obliques inverses de `\frac` ou `\times`. Pour un [tableau de valeurs](donnees/classes/premiere-stmg/fonctions-affines/normal-03.yaml), utilisez un bloc multiligne `|-`.
- **Unités.** Écrivez une grandeur avec `\qty`, comme `$\qty{11}{cm}$`, `$\qty{5{,}5}{m^2}$`, `$\qty{20}{\percent}$` ou `$\qty{ {{a}} }{\euro}$`, et une unité après une expression avec `\unit`, comme `$9\pi\,\unit{cm}$`. L’unité reste ainsi collée à son nombre, et l’application écrit le nombre à la française, avec une virgule et des espaces entre les milliers. Une égalité entre grandeurs s’écrit d’un seul tenant : `$\qty{1}{km} = \qty{1\,000}{m}$`.
- **Correction.** Dans `explanation`, donnez le raisonnement qui permet de retrouver la réponse. Les propositions sont mélangées à l’écran. Nommez donc la réponse (« négatif ») plutôt que sa position (« le premier choix »).

### Choisir le type de réponse

| Exemple | Champs à renseigner |
| --- | --- |
| [Choix unique ou multiple](donnees/classes/premiere-stmg/proportions-evolutions/30.yaml) | `type: choice`, au moins deux propositions distinctes dans `choices` et les indices des bonnes réponses dans `answers`. La numérotation commence à **1**. |
| [Phrase à compléter](donnees/classes/seconde/echantillonnage/25.yaml) | `type: choice` et `fillBlank: true`. Marquez un seul trou avec `…` ou `\dots` dans une formule et indiquez une seule bonne réponse. |
| [Associations](donnees/classes/quatrieme/probabilites/15.yaml) | `type: association`. Dans `associations`, reliez chaque élément à une réponse distincte. Prévoyez au moins deux paires. |
| [Réponse à saisir](donnees/classes/quatrieme/probabilites/20.yaml) | `type: input` et `answer`. Pour les nombres, `0,3`, `0.3` et `3/10` sont équivalents. Ajoutez `decimalOnly: true` pour exclure les fractions. |
| [Vrai ou faux](donnees/classes/premiere-stmg/loi-bernoulli/29.yaml) | `type: yesNo` avec `answer: true` ou `answer: false`. |
| [Expression](donnees/classes/seconde/calcul-litteral-equations/1.yaml) | `type: expression` et `answer`, écrite comme au clavier mathématique : `3x+12`, `(x+1)(x-2)`, `2√3` ou `3/4`. Ajoutez `form: developed` pour exiger une forme développée et réduite, ou `form: factored` pour une forme factorisée. |
| [Plusieurs champs](donnees/classes/seconde/geometrie-reperee/12.yaml) | `type: fields`. Dans `fields`, écrivez une ligne comme `'$I([[3]];[[-1]])$'` ou un tableau, sous forme de liste de lignes. Chaque case `[[…]]` contient sa réponse. |
| [Rangement](donnees/classes/seconde/ensembles-de-nombres/9.yaml) | `type: order` et les éléments dans l’ordre attendu sous `items`. Le champ facultatif `separator`, comme `'$<$'`, s’affiche entre deux éléments. |

### Saisir une expression

L’élève tape les expressions, les cases des champs multiples et leurs nombres sur un clavier mathématique : chiffres, signes, parenthèses, fractions, puissances, racines carrées et lettres de la réponse attendue. Les réponses numériques utilisent une version réduite de ce clavier, avec la touche fraction sauf si `decimalOnly` vaut `true`. L’application compare les deux expressions en les évaluant pour plusieurs valeurs des lettres. Elle refuse ensuite une réponse plus compliquée que celle attendue, comme $\sqrt{144}$ au lieu de $12$, une fraction réductible ou une racine carrée à simplifier. Si la réponse est égale mais pas sous la forme demandée, la correction le signale.

Le compilateur vérifie que chaque réponse attendue se lit, qu’elle respecte la forme demandée et qu’elle ne contient pas deux signes consécutifs après un tirage, comme `3x+-2`. Pour une variable négative, écrivez plutôt `{{b < 0 ? "-" : "+"}}{{abs(b)}}`.

## Faire varier les nombres

Dans [cet exercice de cinquième](donnees/classes/cinquieme/calcul-litteral/15.yaml), l’application tire une valeur de *x* à chaque présentation. Si elle tire 7, l’élève doit saisir 49 et le corrigé reprend le même 7.

```yaml
category: quick
type: input
variables:
  x: randint(4, 12)
text: Calculer $x^2$ pour $x = {{x}}$.
answer: '{{x*x}}'
explanation: On remplace $x$ par ${{x}}$. On obtient ${{x}}^2 = {{x}}\times {{x}} = {{x*x}}$.
```

- **Variables.** Le bloc `variables` est évalué dans l’ordre, si bien que chaque variable peut utiliser les précédentes. Une variable n’apparaît que là où vous l’insérez. Vous pouvez donc tirer une valeur intermédiaire sans l’afficher. Évitez les noms `e` et `pi`, réservés aux constantes.
- **Valeurs insérées.** Entre doubles accolades, écrivez un nom de variable ou un calcul, comme `{{2 * a + 1}}`. Les décimaux s’affichent avec une virgule, et avec `{,}` à l’intérieur d’une formule, où les milliers sont aussi séparés, comme dans `1\,200`. Les erreurs d’arrondi sont corrigées, si bien que `0.1 + 0.2` donne 0,3.
- **Conditions.** Ajoutez une liste `conditions` pour écarter certains tirages, par exemple `- a != b` ou `- (a * b) % 2 == 0`. L’application tire de nouvelles valeurs jusqu’à les respecter toutes.
- **Formules LaTeX.** Une accolade LaTeX suivie d’une valeur s’écrit avec une espace, comme `\frac{ {{a}} }{2}`, pour ne pas former trois accolades.

| Fonction | Résultat |
| --- | --- |
| `randint(2, 9)` | Un entier entre 2 et 9 inclus |
| `randint(2, 9, [a, b])` | Un entier entre 2 et 9, différent de `a` et de `b` |
| `choice([[3, 4, 5], [5, 12, 13]])` | Un élément de la liste, ici un triplet dont on lit `t[0]`, `t[1]` et `t[2]` |
| `shuffle([n - 2, n, n + 1])` | La liste dans un ordre aléatoire |
| `sort(valeurs)` et `join(valeurs, " ; ")` | La liste triée, puis écrite avec un séparateur |
| `a == 1 ? "" : a` | Une valeur ou une autre selon une condition |
| `paren(b)` | Le nombre, entre parenthèses s’il est négatif, comme dans $5 + (-3)$ |
| `gcd(a, b)` | Le plus grand diviseur commun, par exemple dans la condition `gcd(a, b) == 1` pour une fraction irréductible |
| `[1, 10, 100][size - 1]` | L’élément d’une liste, compté à partir de 0 |

Les fonctions mathématiques de [Scriny](https://pub.dev/packages/scriny), comme `floor`, `round`, `sqrt` ou `abs`, sont aussi disponibles, ainsi que la division entière `~/` et le reste `%`. Le [moteur](lib/template.dart) et le [modèle des questions](lib/question.dart), qui lit et vérifie chaque type, sont partagés par le compilateur et l’application. Le compilateur effectue au moins 200 tirages de chaque question pour vérifier que les valeurs restent affichables, que les propositions restent distinctes et que les réponses décimales attendues en sont bien.

## Écrire des automatismes

Les [automatismes](donnees/entrainement/automatismes/) suivent le même format. Chaque niveau, de la sixième à la terminale, est un dossier. Son fichier `chapter.yaml` donne le nom affiché et, dans `description`, les notions travaillées. La plupart sont des réponses à saisir avec `decimalOnly: true` : l’élève tape un nombre sur un clavier réduit aux chiffres, à la virgule et au signe moins. Les calculs littéraux, les fractions et les racines carrées utilisent le type `expression`. Les lectures graphiques et la géométrie s’appuient sur une figure fixe, autour de laquelle la question varie.

Les notions suivent les automatismes des programmes en vigueur à la rentrée 2026 : 2025 pour la sixième, 2026 pour la cinquième, la seconde et la première, 2020 pour la quatrième et la troisième, 2019 pour la terminale. La première et la terminale visent la voie technologique. Le niveau Troisième prépare aussi la partie sans calculatrice du brevet, qui porte sur tout le cycle 4.

Le fichier [`grade.yaml`](donnees/entrainement/automatismes/grade.yaml) contient `listed: false`. Le dossier n’apparaît donc pas dans la liste des classes, mais l’application le télécharge avec chacune d’elles. Les identifiants de ses dossiers ne doivent pas reprendre ceux d’un chapitre.

## Écrire le calcul mental

Le [calcul mental](donnees/entrainement/calcul-mental/) suit aussi ce format, avec un dossier par opération : `plus`, `minus`, `multiply` et `divide`, ainsi que `chains` pour les calculs en deux étapes. Comme les automatismes, il n’est pas listé et il est téléchargé avec chaque classe.

Ses exercices déclarent des **paramètres** : l’application leur donne une valeur selon les réglages de la série. Chaque paramètre liste ses valeurs permises, et la première sert par défaut. Les variables les utilisent comme les autres.

```yaml
parameters:
  # 1 : de 1 à 10, 2 : de 10 à 100, 3 : de 100 à 1 000.
  size: [1, 2, 3]
  negatives: [false, true]
  decimals: [false, true]
variables:
  lo: '[1, 10, 100][size - 1]'
  hi: '[10, 100, 1000][size - 1]'
  a: '(negatives && randint(0, 3) == 0 ? -1 : 1) * randint(lo, hi)'
```

L’application transmet `size`, `negatives` et `decimals`, ou `inner` et `outer` pour les calculs enchaînés : l’indice de l’opération entre parenthèses et celui de l’opération suivante, dans l’ordre +, −, ×, ÷. Le compilateur vérifie les tirages pour chaque combinaison de valeurs.

## Ajouter une figure

Dans [cet exercice de troisième](donnees/classes/troisieme/fonctions/29.yaml), l’élève cherche les antécédents de zéro par lecture graphique.

<p align="center">
  <img src="donnees/classes/troisieme/fonctions/antecedents.svg" width="330" alt="La ligne brisée passe par les points (−5, 2), (−3, 0), (−2, −2), (0, 2), (2, 2), (4, 0) et (5, −2).">
</p>

Placez [le SVG](donnees/classes/troisieme/fonctions/antecedents.svg) dans le dossier du chapitre et ajoutez le bloc `figure` à la question.

```yaml
figure:
  file: antecedents.svg
  description: Sur la courbe, de gauche à droite, on relève les points de coordonnées (−5 ; 2), (−3 ; 0), (−2 ; −2), (0 ; 2), (2 ; 2), (4 ; 0) et (5 ; −2). Ils sont reliés par des segments.
```

Utilisez un nom composé de lettres minuscules sans accent, de chiffres, de tirets ou de traits de soulignement, suivi de `.svg`. Décrivez les données nécessaires pour résoudre l’exercice avec un lecteur d’écran, sans dévoiler la réponse. Le compilateur intègre la figure pour la consultation hors ligne.

## Compiler et vérifier

Avec **Dart 3.14 ou plus récent**, depuis la racine du dépôt, lancez les mêmes contrôles que GitHub Actions.

```sh
cd questions
dart pub get --enforce-lockfile
dart analyze --fatal-infos
dart test
dart run bin/compile_questions.dart
```

Le [compilateur](bin/compile_questions.dart) signale notamment les énoncés en double dans un chapitre, les indices invalides et les figures manquantes. Après validation, il remplace `website/public/api/v1/`. Seules les sources sont à versionner.

Pour tester les exercices dans le moteur Flutter, continuez depuis `questions/`.

```sh
cd ../app
flutter pub get
flutter test test/question_bank_test.dart
```

Le [test de la banque](../app/test/question_bank_test.dart) relit chaque classe, enregistre les questions dans une base temporaire, vérifie les corrections après mélange, analyse les formules et décode les figures. Il effectue cinq tirages pour chaque énoncé à données variables et compose une série de vingt automatismes à chaque niveau.

<details>
<summary><strong>Quels fichiers le compilateur publie-t-il ?</strong></summary>

Les chemins suivants sont relatifs à `/api/v1/` sur le [site de l’application](https://revise.mes-cours-de-maths.fr/api/v1/index.json).

| Fichier | Contenu |
| --- | --- |
| `index.json` | Liste ordonnée des classes |
| `seconde/index.json` | Nom de la classe et liste de ses chapitres |
| `seconde/bundle.json` | Toute la classe en un téléchargement, figures et corrigés compris |
| `automatismes/bundle.json` | Les automatismes de tous les niveaux, téléchargés avec chaque classe |
| `calcul-mental/bundle.json` | Les exercices de calcul mental, téléchargés avec chaque classe |
| `seconde/calcul-litteral-equations/index.json` | Métadonnées du chapitre et liste des questions |
| `seconde/calcul-litteral-equations/1.json` | Un exercice individuel |

Le [site et l’API](../website/README.md#publication-sur-github-pages) sont publiés ensemble.

</details>
