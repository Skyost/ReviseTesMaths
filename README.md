<h1 align="center">
  <a href="https://revise.mes-cours-de-maths.fr/">
    <img src="website/public/images/social/open-graph.png" alt="Révise tes maths ! Du collège au lycée, plus de 3 000 questions corrigées." width="780">
  </a>
</h1>

<p align="center">
  <strong>Et plus vite que ça !</strong><br>
  Des séries de maths à votre rythme, même hors ligne, sans compte ni publicité.
</p>

<p align="center">
  <a href="https://apps.apple.com/app/id6848731253"><img src=".github/images/app-store.png" width="176" alt="Télécharger sur l’App Store pour iPhone et iPad"></a>
  <a href="https://play.google.com/store/apps/details?id=fr.skyost.revisetesmaths"><img src=".github/images/google-play.png" width="176" alt="Télécharger sur Google Play pour Android"></a>
</p>

<p align="center">
  <a href="https://revise.mes-cours-de-maths.fr/#quiz"><strong>Essayer le mini-quiz</strong></a>
  · <a href="https://revise.mes-cours-de-maths.fr/#captures">Voir les captures</a>
  · <a href="https://mes-cours-de-maths.fr/">Retrouver les cours</a>
  · <a href="https://github.com/Skyost/ReviseTesMaths/releases">Versions</a>
  · <a href="#contribuer">Contribuer</a>
</p>

## Une question pour commencer

> Le prix d’un article augmente de **25 %**. De quel pourcentage doit-il baisser pour revenir au prix de départ ?

<details>
<summary><strong>Voir la correction</strong></summary>

**Il doit baisser de 20 %.** Un article à 80 € passe à 100 € après la hausse. Pour revenir à 80 €, on retire 20 € sur les **100 €** du nouveau prix. C’est le changement de prix de référence qui fait toute la différence.

[Retrouver la question de première STMG](questions/donnees/classes/premiere-stmg/proportions-evolutions/27.yaml) · [Explorer le chapitre](questions/donnees/classes/premiere-stmg/proportions-evolutions/)

</details>

## À vous de jouer

**Révisez un chapitre.** Choisissez votre classe, puis lancez une série de questions rapides, de problèmes plus longs ou des deux. **Plus de 3 000 questions corrigées** couvrent **environ 80 chapitres** de [Mes cours de maths](https://mes-cours-de-maths.fr/), de la sixième à la première STMG. Une fois votre classe téléchargée, les énoncés, les figures et les corrigés restent disponibles hors ligne.

**Travaillez vos automatismes.** Revoyez les fractions de sixième ou les dérivées de terminale sans changer de classe. En calcul mental, choisissez vos opérations, ajoutez des décimaux ou des nombres négatifs et lancez le chrono si vous souhaitez gagner en vitesse.

**Revenez sur vos erreurs.** À la fin de la série, comparez vos réponses au corrigé. Les pastilles indiquent les chapitres à revoir. Vous pouvez aussi programmer un rappel ou créer vos propres séries avec vos énoncés et vos corrections.

## Dans ce dépôt

| Vous souhaitez… | Guide | Outils |
| --- | --- | --- |
| Lancer l’application, modifier un écran ou générer les captures | [Application](app/README.md) | Flutter · Dart |
| Corriger un exercice, écrire une variante ou ajouter une figure | [Banque de questions](questions/README.md) | YAML · SVG · Dart |
| Modifier le site, le mini-quiz ou la publication | [Site web](website/README.md) | Nuxt · TypeScript · Playwright |

Le [compilateur](questions/bin/compile_questions.dart) transforme les exercices en fichiers JSON. [GitHub Actions](.github/workflows/website.yml) les publie avec le site sur GitHub Pages. L’application consulte [la liste des classes](https://revise.mes-cours-de-maths.fr/api/v1/index.json) et télécharge la classe choisie en une seule fois.

## Contribuer

Une erreur dans un exercice ? [Signalez-la](https://github.com/Skyost/ReviseTesMaths/issues/new?template=bug_report.md) en indiquant la classe, le chapitre et l’énoncé. Si les nombres changent d’une série à l’autre, joignez les valeurs qui ont posé problème.

Pour proposer une modification, suivez le guide du dossier concerné et ouvrez une pull request vers `main`. Vous pouvez aussi [suggérer une fonctionnalité](https://github.com/Skyost/ReviseTesMaths/issues/new?template=feature_request.md).
