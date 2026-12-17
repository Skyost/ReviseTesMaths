<h1 align="center">
  <a href="https://revise.mes-cours-de-maths.fr/">
    <img src="website/public/images/social/open-graph.png" alt="Révise tes maths ! Du collège au lycée, 3 200 questions corrigées." width="780">
  </a>
</h1>

<p align="center">
  <strong>Et plus vite que ça !</strong><br>
  Des séries de maths à ton rythme, même hors ligne, sans compte ni publicité.
</p>

<p align="center">
  <a href="https://revise.mes-cours-de-maths.fr/#quiz"><strong>Essayer le mini-quiz</strong></a>
  · <a href="https://revise.mes-cours-de-maths.fr/#captures">Voir les captures</a>
  · <a href="https://mes-cours-de-maths.fr/">Retrouver les cours</a>
  · <a href="#contribuer">Contribuer</a>
</p>

## Une question pour commencer

> Le prix d’un article augmente de **25 %**. De quel pourcentage doit-il baisser pour revenir au prix de départ ?

<details>
<summary><strong>Voir la correction</strong></summary>

**Il doit baisser de 20 %.** Un article à 80 € passe à 100 € après la hausse. Pour revenir à 80 €, on retire 20 € sur les **100 €** du nouveau prix. C’est le changement de prix de référence qui fait toute la différence.

[Retrouver la question de première STMG](questions/donnees/classes/premiere-stmg/proportions-evolutions/27.yaml) · [Explorer le chapitre](questions/donnees/classes/premiere-stmg/proportions-evolutions/)

</details>

## À toi de jouer

**Révise un chapitre.** Choisis ta classe, puis lance une série de questions rapides, de problèmes plus longs ou des deux. Les **3 200 questions corrigées** suivent les **80 chapitres** de [Mes cours de maths](https://mes-cours-de-maths.fr/), de la sixième à la première STMG. Une fois ta classe téléchargée, les énoncés, les figures et les corrigés restent disponibles hors ligne.

**Travaille tes automatismes.** Revois les fractions de sixième ou les logarithmes de terminale sans changer de classe. En calcul mental, choisis tes opérations, ajoute des décimaux ou des nombres négatifs et lance le chrono si tu veux gagner en vitesse.

**Reviens sur tes erreurs.** À la fin de la série, compare tes réponses au corrigé. Les pastilles indiquent les chapitres à revoir. Tu peux aussi programmer un rappel ou créer tes propres séries avec tes énoncés et tes corrections.

## Téléchargement

L’application arrive bientôt sur les stores. En attendant, tu peux [essayer trois questions dans ton navigateur](https://revise.mes-cours-de-maths.fr/#quiz), [suivre les versions sur GitHub](https://github.com/Skyost/ReviseTesMaths/releases) ou [lancer l’application avec Flutter](app/README.md).

## Dans ce dépôt

| Tu veux… | Guide | Outils |
| --- | --- | --- |
| Lancer l’application, modifier un écran ou générer les captures | [Application](app/README.md) | Flutter · Dart |
| Corriger un exercice, écrire une variante ou ajouter une figure | [Banque de questions](questions/README.md) | YAML · SVG · Dart |
| Modifier le site, le mini-quiz ou la publication | [Site web](website/README.md) | Nuxt · TypeScript · Playwright |

Le [compilateur](questions/bin/compile_questions.dart) transforme les exercices en fichiers JSON. [GitHub Actions](.github/workflows/website.yml) les publie avec le site sur GitHub Pages. L’application consulte [la liste des classes](https://revise.mes-cours-de-maths.fr/api/v1/index.json) et télécharge la classe choisie en une seule fois.

## Contribuer

Une erreur dans un exercice ? [Signale-la](https://github.com/Skyost/ReviseTesMaths/issues/new?template=bug_report.md) en indiquant la classe, le chapitre et l’énoncé. Si les nombres changent d’une série à l’autre, joins les valeurs qui ont posé problème.

Pour proposer une modification, suis le guide du dossier concerné et ouvre une pull request vers `main`. Tu peux aussi [suggérer une fonctionnalité](https://github.com/Skyost/ReviseTesMaths/issues/new?template=feature_request.md).

---

<p align="center">
  Un projet libre de <a href="https://skyost.eu/">Hugo Delaunay</a>, professeur de mathématiques · <a href="LICENSE">GNU GPL v3</a><br>
  Soutenir le projet sur <a href="https://github.com/sponsors/Skyost">GitHub Sponsors</a>, <a href="https://ko-fi.com/Skyost">Ko-fi</a> ou <a href="https://paypal.me/Skyost">PayPal</a>
</p>
