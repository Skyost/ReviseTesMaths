part of 'question.dart';

/// Generates middle school fluency exercises.
extension _MiddleSchoolExercises on Random {
  /// Returns the exercises for [FluencyLevel.sixieme].
  List<_FluencyExercise> get sixieme => [
    () {
      int n = _draw(12, 89);
      return FluencyQuestion(
        text: 'Combien faut-il ajouter à $n pour obtenir 100 ?',
        answer: 100 - n,
        explanation: 'On calcule \$100 - $n = ${100 - n}\$.',
      );
    },
    () {
      int part = _draw(3, 25);
      return FluencyQuestion(
        text: 'Combien valent les trois quarts de ${4 * part} ?',
        answer: 3 * part,
        explanation: 'Un quart vaut \$${4 * part} \\div 4 = $part\$. Trois quarts valent \$3 \\times $part = ${3 * part}\$.',
      );
    },
    () {
      int n = _draw(12, 98);
      return FluencyQuestion(
        text: 'Convertis ${decimalText(n / 10)} m en centimètres.',
        answer: n * 10,
        explanation: 'Un mètre vaut 100 cm. On multiplie donc ${decimalText(n / 10)} par 100, ce qui donne ${n * 10} cm.',
      );
    },
    () {
      int a = _draw(6, 15);
      int b = _draw(2, 5);
      return FluencyQuestion(
        text: 'Un rectangle mesure $a cm sur $b cm. Quel est son périmètre en cm ?',
        answer: 2 * (a + b),
        explanation: 'On additionne deux longueurs et deux largeurs. \$2 \\times ($a + $b) = ${2 * (a + b)}\$.',
      );
    },
    () {
      int h = _draw(1, 4);
      int m = _draw(5, 55);
      return FluencyQuestion(
        text: 'Combien de minutes représentent $h h $m min ?',
        answer: 60 * h + m,
        explanation: 'Une heure compte 60 minutes. \$$h \\times 60 + $m = ${60 * h + m}\$.',
      );
    },
    () {
      int n = _draw(1, 19) * 10 + _draw(1, 9);
      return FluencyQuestion(
        text: 'Écris $n dixièmes sous forme décimale.',
        answer: n / 10,
        explanation: 'Dix dixièmes font une unité. On divise $n par 10 et on obtient ${decimalText(n / 10)}.',
      );
    },
    () {
      int a = _draw(3, 9);
      int b = _draw(4, 12);
      return FluencyQuestion(
        text: 'On répartit ${a * b} cartes à parts égales entre $a joueurs. Combien de cartes chacun reçoit-il ?',
        answer: b,
        explanation: 'On cherche le facteur manquant. \$$a \\times $b = ${a * b}\$. Chaque joueur reçoit $b cartes.',
      );
    },
    () {
      int a = _draw(6, 12);
      int b = _draw(2, 5);
      return FluencyQuestion(
        text: 'Un rectangle mesure $a cm sur $b cm. Quelle est son aire en cm² ?',
        answer: a * b,
        explanation: 'On multiplie la longueur par la largeur. \$$a \\times $b = ${a * b}\$.',
      );
    },
  ];

  /// Returns the exercises for [FluencyLevel.cinquieme].
  List<_FluencyExercise> get cinquieme => [
    () {
      int a = _draw(2, 14);
      int b = _draw(3, 18);
      return FluencyQuestion(
        text: 'Il fait −$a °C. La température augmente de $b °C. Quelle température en °C obtient-on ?',
        answer: b - a,
        explanation: 'Une hausse correspond à une addition. \$-$a + $b = ${b - a}\$.',
      );
    },
    () {
      int a = _draw(2, 5);
      int unit = _draw(2, 9);
      int b = _draw(6, 12);
      return FluencyQuestion(
        text: '$a cahiers identiques coûtent ${a * unit} €. Combien coûtent $b cahiers en euros ?',
        answer: b * unit,
        explanation: 'Un cahier coûte \$${a * unit} \\div $a = $unit\$ €. Les $b cahiers coûtent \$$b \\times $unit = ${b * unit}\$ €.',
      );
    },
    () {
      int a = _draw(5, 14) * 5;
      int b = _draw(7, 17) * 5;
      return FluencyQuestion(
        text: 'Dans un triangle, deux angles mesurent $a° et $b°. Combien de degrés mesure le troisième ?',
        answer: 180 - a - b,
        explanation: 'La somme des angles vaut 180°. On calcule \$180 - $a - $b = ${180 - a - b}\$.',
      );
    },
    () {
      int n = _draw(3, 28);
      return FluencyQuestion(
        text: 'Calcule 20 % de ${5 * n}.',
        answer: n,
        explanation: '20 % correspondent à un cinquième. \$${5 * n} \\div 5 = $n\$.',
      );
    },
    () {
      int a = _draw(1, 6);
      int b = _draw(2, 8);
      int d = _draw(7, 13);
      return FluencyQuestion(
        text: 'Complète avec le numérateur manquant. \$\\frac{$a}{$d} + \\frac{$b}{$d} = \\frac{?}{$d}\$',
        answer: a + b,
        explanation: 'On garde le dénominateur $d et on additionne les numérateurs. \$$a + $b = ${a + b}\$.',
      );
    },
    () {
      int a = _draw(2, 8);
      int b = _draw(1, 12);
      int x = _draw(2, 9);
      return FluencyQuestion(
        text: 'Calcule \$${a}x + $b\$ pour \$x = $x\$.',
        answer: a * x + b,
        explanation: 'On remplace \$x\$ par $x. \$$a \\times $x + $b = ${a * x + b}\$.',
      );
    },
    () {
      int scale = _draw(2, 9);
      int cm = _draw(3, 12);
      return FluencyQuestion(
        text: 'Sur une carte, 1 cm représente $scale km. Quelle distance réelle en km représentent $cm cm ?',
        answer: cm * scale,
        explanation: 'Chaque centimètre représente $scale km. \$$cm \\times $scale = ${cm * scale}\$.',
      );
    },
    () {
      int half = _draw(2, 8);
      int h = _draw(3, 12);
      return FluencyQuestion(
        text: 'Un triangle a une base de ${half * 2} cm et une hauteur associée de $h cm. Quelle est son aire en cm² ?',
        answer: half * h,
        explanation: 'On divise par deux le produit de la base par la hauteur. \$\\frac{${2 * half} \\times $h}{2} = ${half * h}\$.',
      );
    },
  ];

  /// Returns the exercises for [FluencyLevel.quatrieme].
  List<_FluencyExercise> get quatrieme => [
    () {
      int a = _draw(2, 12);
      int b = _draw(2, 10);
      return FluencyQuestion(
        text: 'Calcule \$(-$a) \\times (-$b)\$.',
        answer: a * b,
        explanation: 'Le produit de deux nombres négatifs est positif. \$$a \\times $b = ${a * b}\$.',
      );
    },
    () {
      int a = _draw(2, 9);
      int b = _draw(2, 12);
      return FluencyQuestion(
        text: 'Calcule \$\\frac{$a}{$b} \\times ${b * 3}\$.',
        answer: a * 3,
        explanation: 'On simplifie par $b. Il reste \$$a \\times 3 = ${a * 3}\$.',
      );
    },
    () {
      int a = _draw(2, 8);
      int b = _draw(2, 12);
      int x = _draw(2, 9);
      return FluencyQuestion(
        text: 'Résous \$${a}x + $b = ${a * x + b}\$.',
        answer: x,
        explanation: 'On soustrait $b, puis on divise par $a. \$x = ${a * x} \\div $a = $x\$.',
      );
    },
    () {
      int k = _draw(1, 10);
      final (int a, int b, int c) = randomElement([(3, 4, 5), (5, 12, 13)]);
      return FluencyQuestion(
        text: 'Dans un triangle rectangle, les côtés de l’angle droit mesurent ${k * a} cm et ${k * b} cm. Quelle est la longueur de l’hypoténuse en cm ?',
        answer: k * c,
        explanation: 'D’après le théorème de Pythagore, \$${k * a}^2 + ${k * b}^2 = ${k * c}^2\$. L’hypoténuse mesure ${k * c} cm.',
      );
    },
    () {
      int a = _draw(2, 8);
      int b = _draw(1, 9);
      return FluencyQuestion(
        text: 'Quel entier \$n\$ vérifie \$10^{$a} \\times 10^{-$b} = 10^n\$ ?',
        answer: a - b,
        explanation: 'On additionne les exposants. \$n = $a + (-$b) = ${a - b}\$.',
      );
    },
    () {
      int n = _draw(3, 30);
      return FluencyQuestion(
        text: 'Le prix d’un article à ${4 * n} € baisse de 25 %. Quel est son nouveau prix en euros ?',
        answer: 3 * n,
        explanation: 'La réduction vaut un quart du prix, soit $n €. Il reste \$${4 * n} - $n = ${3 * n}\$ €.',
      );
    },
    () {
      int n = _draw(5, 16);
      int d = _draw(1, 4);
      return FluencyQuestion(
        text: 'Quelle est la moyenne de ${n + d}, ${n - d} et $n ?',
        answer: n,
        explanation: 'On divise la somme par trois. \$\\frac{${n + d} + ${n - d} + $n}{3} = $n\$.',
      );
    },
    () {
      int v = _draw(3, 18) * 5;
      int h = _draw(2, 5);
      return FluencyQuestion(
        text: 'Un véhicule parcourt ${v * h} km en $h h. Quelle est sa vitesse moyenne en km/h ?',
        answer: v,
        explanation: 'On divise la distance par la durée. \$${v * h} \\div $h = $v\$.',
      );
    },
  ];

  /// Returns the exercises for [FluencyLevel.troisieme].
  List<_FluencyExercise> get troisieme => [
    () {
      int n = _draw(3, 20);
      return FluencyQuestion(
        text: 'Calcule \$\\sqrt{${n * n}}\$.',
        answer: n,
        explanation: 'On cherche le nombre positif dont le carré vaut ${n * n}. Or \$$n^2 = ${n * n}\$.',
      );
    },
    () {
      int a = _draw(2, 8);
      int b = _draw(1, 15);
      int x = _draw(2, 9);
      return FluencyQuestion(
        text: 'On pose \$f(x) = ${a}x - $b\$. Quelle est l’image de $x par \$f\$ ?',
        answer: a * x - b,
        explanation: 'On remplace \$x\$ par $x. \$f($x) = $a \\times $x - $b = ${a * x - b}\$.',
      );
    },
    () {
      int n = _draw(2, 15);
      int a = _draw(2, 6);
      return FluencyQuestion(
        text: 'Quel est le plus grand diviseur commun de ${a * n} et ${(a + 1) * n} ?',
        answer: n,
        explanation: 'Leur différence vaut $n. Tout diviseur commun divise cette différence, et $n divise les deux nombres.',
      );
    },
    () {
      int n = _draw(2, 19);
      return FluencyQuestion(
        text: 'Parmi 20 cartes, $n portent une étoile. On en tire une au hasard. Quel est le pourcentage de chances de tirer une étoile ?',
        answer: n * 5,
        explanation: 'On rapporte la proportion à 100. \$\\frac{$n}{20} = \\frac{${5 * n}}{100}\$. La probabilité est de ${5 * n} %.',
      );
    },
    () {
      int n = _draw(3, 20);
      int p = _draw(1, 5);
      return FluencyQuestion(
        text: 'Un prix passe de ${n * 10} € à ${n * (10 + p)} €. Quel est le pourcentage d’augmentation ?',
        answer: p * 10,
        explanation: 'On divise la hausse par le prix initial. \$\\frac{${n * p}}{${10 * n}} \\times 100 = ${p * 10}\$.',
      );
    },
    () {
      int k = _draw(2, 7);
      int a = _draw(3, 12);
      return FluencyQuestion(
        text: 'On agrandit un carré de côté $a cm en multipliant les longueurs par $k. Combien mesure son périmètre en cm ?',
        answer: 4 * a * k,
        explanation: 'Le nouveau côté mesure ${a * k} cm. Le périmètre vaut \$4 \\times ${a * k} = ${4 * a * k}\$ cm.',
      );
    },
    () {
      int a = _draw(2, 9);
      int b = _draw(1, 12);
      return FluencyQuestion(
        text: 'Complète la factorisation. \$${a}x + ${a * b} = $a(x + ?)\$',
        answer: b,
        explanation: 'Le facteur commun est $a. On divise le terme constant par $a. \$${a * b} \\div $a = $b\$.',
      );
    },
    () {
      int n = _draw(5, 28);
      List<int> values = [n - 4, n - 2, n, n + 1, n + 6];
      String ordered = values.join(' • ');
      values.shuffle(this);
      return FluencyQuestion(
        text: 'Quelle est la médiane de cette série ?\n\n${values.join(' • ')}',
        answer: n,
        explanation: 'Dans la série ordonnée ($ordered), la troisième valeur est $n.',
      );
    },
  ];
}
