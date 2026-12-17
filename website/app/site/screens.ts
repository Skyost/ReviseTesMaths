/** The size of every screenshot, in pixels. */
export const screenSize = { width: 1170, height: 2532 }

/**
 * Screenshots in navigation order. Each screen has two notes, displayed from top to bottom.
 * A note's `x` and `y` locate its arrow tip as percentages of the frame's width and
 * height, measured from the top left. The same coordinates anchor the mobile markers.
 */
export const screens = [
  {
    image: '/images/screenshots/niveaux.webp',
    title: 'Ta classe',
    icon: 'lucide:graduation-cap',
    alt: 'Sélection de la classe avec 16 chapitres en sixième et 14 en cinquième.',
    notes: [
      {
        title: 'Un niveau à la fois',
        text: 'Choisis ta classe pour télécharger tous ses chapitres.',
        x: 83,
        y: 23
      },
      {
        title: 'Même hors ligne',
        text: 'Une fois les questions téléchargées, tu peux réviser sans connexion.',
        x: 91,
        y: 73
      }
    ]
  },
  {
    image: '/images/screenshots/chapitres.webp',
    title: 'Les chapitres',
    icon: 'lucide:book-open',
    alt: 'Accueil de seconde avec sept jours de révision consécutifs et six chapitres à revoir aujourd’hui.',
    notes: [
      {
        title: 'Garde la flamme !',
        text: 'Elle indique combien de jours de suite tu as révisé.',
        x: 67,
        y: 6.2
      },
      {
        title: 'Ta révision du jour',
        text: 'Retrouve les chapitres « À revoir » dans une seule série.',
        x: 94,
        y: 75
      }
    ]
  },
  {
    image: '/images/screenshots/figure.webp',
    title: 'Les questions',
    icon: 'lucide:list-checks',
    alt: 'Question de lecture graphique sur le nombre d’antécédents de 0 par une fonction représentée dans un repère.',
    notes: [
      {
        title: 'Un graphique à lire',
        text: 'Touche la loupe pour agrandir la figure.',
        x: 89,
        y: 30
      },
      {
        title: 'À toi de jouer !',
        text: 'Repère les points de la courbe situés sur l’axe des abscisses.',
        x: 90,
        y: 66
      }
    ]
  },
  {
    image: '/images/screenshots/bilan.webp',
    title: 'Le bilan',
    icon: 'lucide:trophy',
    alt: 'Fin de la série avec neuf bonnes réponses sur dix en 2 minutes et 18 secondes.',
    notes: [
      {
        title: 'Bravo !',
        text: 'Tu as trouvé neuf bonnes réponses sur dix, en 2 minutes et 18 secondes.',
        x: 68,
        y: 62
      },
      {
        title: 'Encore un effort !',
        text: 'Ouvre la correction pour voir ce qui t’a échappé.',
        x: 80,
        y: 79
      }
    ]
  },
  {
    image: '/images/screenshots/correction.webp',
    title: 'Les corrections',
    icon: 'lucide:pen-line',
    alt: 'Correction détaillée d’une question sur le double produit dans le développement de (3x + 4)².',
    notes: [
      {
        title: 'Un doute ?',
        text: 'Ouvre une question pour retrouver l’énoncé et ta réponse.',
        x: 94,
        y: 28
      },
      {
        title: 'Gare au facteur 2 !',
        text: 'Le double produit vaut 2 × 3x × 4 = 24x, et non 12x.',
        x: 94,
        y: 71
      }
    ]
  },
  {
    image: '/images/screenshots/mental.webp',
    title: 'Le calcul mental',
    icon: 'lucide:calculator',
    alt: 'Choix des opérations, de la taille des nombres, des décimaux, des calculs enchaînés et du chronomètre.',
    notes: [
      {
        title: 'À toi de choisir',
        text: 'Règle le nombre de questions et les opérations à travailler.',
        x: 93,
        y: 26
      },
      {
        title: 'Un défi de plus ?',
        text: 'Active les calculs enchaînés pour combiner plusieurs opérations.',
        x: 93,
        y: 69
      }
    ]
  }
]

/** A screenshot and its annotations, shared by the gallery and the enlarged view. */
export type GalleryItem = typeof screens[number]
