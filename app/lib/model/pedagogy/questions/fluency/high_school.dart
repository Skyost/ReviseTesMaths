part of 'question.dart';

/// Generates high school fluency exercises.
extension _HighSchoolExercises on Random {
  /// Returns the exercises for [FluencyLevel.seconde].
  List<_FluencyExercise> get seconde => [
    () {
      int a = _draw(1, 12);
      int x = _draw(2, 9);
      return FluencyQuestion(
        text: 'Soit \$f(x) = x^2 - $a\$. Calcule \$f(-$x)\$.',
        answer: x * x - a,
        explanation: 'On élève le nombre négatif au carré. \$(-$x)^2 - $a = ${x * x} - $a = ${x * x - a}\$.',
      );
    },
    () {
      int x = _draw(1, 10);
      int y = _draw(1, 8);
      int z = _draw(1, 12);
      return FluencyQuestion(
        text: 'On donne \$A($x;$y)\$ et \$B(-$z;2)\$. Quelle est l’abscisse du vecteur \$\\overrightarrow{AB}\$ ?',
        answer: -z - x,
        explanation: 'On soustrait l’abscisse du point de départ à celle du point d’arrivée. \$x_B - x_A = -$z - $x = ${-z - x}\$.',
      );
    },
    () {
      int a = _draw(1, 15);
      int b = _draw(2, 18);
      return FluencyQuestion(
        text: 'On donne \$A(2;-$a)\$ et \$B(6;$b)\$. Quelle est l’ordonnée du milieu de \$[AB]\$ ?',
        answer: (b - a) / 2,
        explanation: 'On fait la moyenne des ordonnées. \$\\frac{-$a + $b}{2}\$ vaut ${decimalText((b - a) / 2)}.',
      );
    },
    () {
      int dx = _draw(2, 6);
      int slope = _draw(-6, 6);
      int y = _draw(1, 8);
      return FluencyQuestion(
        text: 'La droite passe par \$A(1;$y)\$ et \$B(${dx + 1};${y + dx * slope})\$. Quel est son coefficient directeur ?',
        answer: slope,
        explanation: 'On divise la variation des ordonnées par celle des abscisses. \$\\frac{${dx * slope}}{$dx} = $slope\$.',
      );
    },
    () {
      int total = _draw(4, 12) * 5;
      int a = _draw(4, 9);
      int b = _draw(3, 10);
      return FluencyQuestion(
        text: 'Dans un groupe de $total élèves, $a jouent au tennis, $b au handball et 2 aux deux sports. Combien pratiquent au moins un de ces sports ?',
        answer: a + b - 2,
        explanation: 'Les deux élèves qui pratiquent les deux sports ont été comptés deux fois. \$$a + $b - 2 = ${a + b - 2}\$.',
      );
    },
    () {
      int price = _draw(1, 15) * 100;
      int p = _draw(1, 4) * 10;
      int raised = price * (100 + p) ~/ 100;
      int result = raised * (100 - p) ~/ 100;
      return FluencyQuestion(
        text: 'Un prix de $price € augmente de $p %, puis baisse de $p %. Quel est le prix final en euros ?',
        answer: result,
        explanation: 'Après la hausse, le prix vaut $raised €. La baisse porte sur $raised € et vaut ${raised - result} €. Il reste $result €.',
      );
    },
    () {
      int k = _draw(2, 7);
      int n = _draw(2, 9);
      return FluencyQuestion(
        text: 'Trouve l’exposant \$n\$ dans \$0{,}${'0' * (k - 1)}$n = $n \\times 10^n\$.',
        answer: -k,
        explanation: 'On décale la virgule de $k rangs vers la droite pour obtenir $n. L’exposant est donc −$k.',
      );
    },
    () {
      int a = _draw(2, 9);
      int b = _draw(1, 12);
      return FluencyQuestion(
        text: 'Quelle est la solution positive de \$(x + $a)(x - $b) = 0\$ ?',
        answer: b,
        explanation: 'Un produit est nul si l’un des facteurs est nul. Les solutions sont \$-$a\$ et \$$b\$. On garde $b.',
      );
    },
  ];

  /// Returns the exercises for [FluencyLevel.premiere].
  List<_FluencyExercise> get premiere => [
    () {
      int b = _draw(2, 10);
      int c = _draw(1, 15);
      return FluencyQuestion(
        text: 'Quel est le discriminant de \$x^2 + ${b}x + $c\$ ?',
        answer: b * b - 4 * c,
        explanation: 'On utilise \$\\Delta = b^2 - 4ac\$. Ici, \$\\Delta = $b^2 - 4 \\times 1 \\times $c = ${b * b - 4 * c}\$.',
      );
    },
    () {
      int a = _draw(1, 6);
      int x = _draw(1, 10);
      int c = _draw(1, 15);
      String coefficient = a == 1 ? '' : a.toString();
      return FluencyQuestion(
        text: 'Quelle est l’abscisse du sommet de la parabole d’équation \$y = ${coefficient}x^2 - ${2 * a * x}x + $c\$ ?',
        answer: x,
        explanation: 'L’abscisse du sommet vaut \$-\\frac{b}{2a} = \\frac{${2 * a * x}}{${2 * a}} = $x\$.',
      );
    },
    () {
      int a = _draw(2, 6);
      int b = _draw(2, 9);
      int x = _draw(1, 6);
      return FluencyQuestion(
        text: 'Soit \$f(x) = ${a}x^2 + ${b}x\$. Calcule \$f^{\\prime}($x)\$.',
        answer: 2 * a * x + b,
        explanation: 'On dérive chaque terme. \$f^{\\prime}(x) = ${2 * a}x + $b\$, donc \$f^{\\prime}($x) = ${2 * a * x + b}\$.',
      );
    },
    () {
      int a = _draw(1, 12);
      int r = _draw(2, 8);
      int n = _draw(3, 10);
      return FluencyQuestion(
        text: 'La suite arithmétique \$(u_n)\$ a pour premier terme \$u_0 = $a\$ et pour raison $r. Calcule \$u_{$n}\$.',
        answer: a + n * r,
        explanation: 'On ajoute $n fois la raison. \$u_{$n} = $a + $n \\times $r = ${a + n * r}\$.',
      );
    },
    () {
      int a = _draw(2, 6);
      int q = _draw(2, 3);
      int n = _draw(2, 4);
      int result = a * pow(q, n).toInt();
      return FluencyQuestion(
        text: 'La suite géométrique \$(v_n)\$ vérifie \$v_0 = $a\$ et a pour raison $q. Calcule \$v_{$n}\$.',
        answer: result,
        explanation: 'On multiplie $n fois par la raison. \$v_{$n} = $a \\times $q^{$n} = $result\$.',
      );
    },
    () {
      int a = _draw(1, 9);
      int b = _draw(2, 9);
      return FluencyQuestion(
        text: 'Une classe compte ${a + 10} élèves, dont 10 internes. Parmi les internes, $b jouent du piano. On choisit un interne au hasard. Quelle est la probabilité en pourcentage qu’il joue du piano ?',
        answer: b * 10,
        explanation: 'On se limite aux 10 internes. La probabilité vaut \$\\frac{$b}{10}\$, soit ${b * 10} %.',
      );
    },
    () {
      int a = _draw(1, 8);
      int b = _draw(2, 7);
      int c = _draw(2, 6);
      return FluencyQuestion(
        text: 'Dans un repère orthonormé, on donne \$\\vec u = ($a;$b)\$ et \$\\vec v = ($c;-2)\$. Calcule \$\\vec u \\cdot \\vec v\$.',
        answer: a * c - 2 * b,
        explanation: 'On additionne les produits des coordonnées correspondantes. \$$a \\times $c + $b \\times (-2) = ${a * c - 2 * b}\$.',
      );
    },
    () {
      int n = _draw(7, 14);
      int d = _draw(1, 3);
      return FluencyQuestion(
        text: 'Une note de ${n + d} a un coefficient 2 et une note de ${n - 2 * d} a un coefficient 1. Quelle est la moyenne pondérée ?',
        answer: n,
        explanation: 'On divise par la somme des coefficients. \$\\frac{2 \\times ${n + d} + ${n - 2 * d}}{3} = $n\$.',
      );
    },
  ];

  /// Returns the exercises for [FluencyLevel.terminale].
  List<_FluencyExercise> get terminale => [
    () {
      int a = _draw(2, 9);
      int b = _draw(1, 12);
      int c = _draw(1, 9);
      return FluencyQuestion(
        text: 'Quelle est la limite de \$\\frac{${a}x^2 + $b}{x^2 + $c}\$ lorsque \$x\$ tend vers \$+\\infty\$ ?',
        answer: a,
        explanation: 'On divise les deux polynômes par \$x^2\$. Les termes \$$b/x^2\$ et \$$c/x^2\$ tendent vers zéro. Il reste \$$a/1 = $a\$.',
      );
    },
    () {
      int a = _draw(2, 12);
      int b = _draw(2, 12);
      return FluencyQuestion(
        text: 'Calcule \$\\ln(e^{$a} \\times e^{$b})\$.',
        answer: a + b,
        explanation: 'On additionne les exposants puis on utilise \$\\ln(e^x)=x\$. Le résultat vaut \$$a + $b = ${a + b}\$.',
      );
    },
    () {
      int a = _draw(1, 7);
      int b = _draw(2, 6);
      return FluencyQuestion(
        text: 'Calcule \$\\int_0^{$b} ${2 * a}x\\,dx\$.',
        answer: a * b * b,
        explanation: 'Une primitive est \$F(x) = ${a == 1 ? '' : a}x^2\$. Donc \$F($b) - F(0) = $a \\times $b^2 = ${a * b * b}\$.',
      );
    },
    () {
      int a = _draw(2, 7);
      int b = _draw(1, 9);
      return FluencyQuestion(
        text: 'Soit \$f(x) = (${a}x + $b)^3\$. Calcule \$f^{\\prime}(0)\$.',
        answer: 3 * a * b * b,
        explanation: 'La dérivée est \$f^{\\prime}(x) = ${3 * a}(${a}x + $b)^2\$. En zéro, elle vaut \$${3 * a} \\times $b^2 = ${3 * a * b * b}\$.',
      );
    },
    () {
      int n = _draw(5, 25);
      return FluencyQuestion(
        text: 'Calcule la somme des entiers de 1 à $n inclus.',
        answer: n * (n + 1) ~/ 2,
        explanation: 'On utilise \$1 + \\ldots + n = \\frac{n(n+1)}{2}\$. Ici, \$\\frac{$n \\times ${n + 1}}{2} = ${n * (n + 1) ~/ 2}\$.',
      );
    },
    () {
      int n = 10 * _draw(2, 10);
      int p = _draw(1, 9);
      return FluencyQuestion(
        text: 'La variable \$X\$ suit la loi binomiale de paramètres $n et 0,$p. Calcule son espérance.',
        answer: n * p ~/ 10,
        explanation: 'On utilise \$E(X) = np\$. Donc \$E(X) = $n \\times 0{,}$p = ${n * p ~/ 10}\$.',
      );
    },
    () {
      int a = _draw(2, 7);
      int b = _draw(1, 12);
      int t = _draw(2, 9);
      return FluencyQuestion(
        text: 'Une droite de l’espace vérifie \$x = 1 + t\$, \$y = 2t\$ et \$z = $b - ${a}t\$. Quelle est la cote du point d’abscisse ${t + 1} ?',
        answer: b - a * t,
        explanation: 'L’abscisse donne \$t = $t\$. On remplace dans la troisième équation. \$z = $b - $a \\times $t = ${b - a * t}\$.',
      );
    },
    () {
      int a = _draw(2, 12);
      int b = _draw(2, 9);
      return FluencyQuestion(
        text: 'Une suite convergente vérifie \$u_{n+1} = \\frac{u_n}{2} + $a\$ et \$u_0 = $b\$. Quelle est sa limite ?',
        answer: 2 * a,
        explanation: 'Sa limite \$L\$ vérifie \$L = L/2 + $a\$. On en déduit \$L/2 = $a\$, puis \$L = ${2 * a}\$.',
      );
    },
  ];
}
