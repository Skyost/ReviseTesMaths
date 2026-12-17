/** The size of every screenshot, in pixels. */
export const screenSize = { width: 1170, height: 2412 }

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
        x: 76,
        y: 24
      },
      {
        title: 'Même hors ligne',
        text: 'Une fois les questions téléchargées, tu peux réviser sans connexion.',
        x: 98,
        y: 93
      }
    ]
  },
  {
    image: '/images/screenshots/chapitres.webp',
    title: 'Les chapitres',
    icon: 'lucide:book-open',
    alt: 'Liste des chapitres de cinquième avec une pastille verte à côté de Proportionnalité.',
    notes: [
      {
        title: 'Garde la flamme !',
        text: 'Elle indique combien de jours de suite tu as révisé.',
        x: 74,
        y: 6.6
      },
      {
        title: 'Une pastille verte ?',
        text: 'Tu viens de réviser ce chapitre. Quand elle passe au rouge, c’est le moment d’y revenir !',
        x: 90,
        y: 76.4
      }
    ]
  },
  {
    image: '/images/screenshots/choix.webp',
    title: 'Les questions',
    icon: 'lucide:list-checks',
    alt: 'Question chronométrée sur la proportionnalité, avec une réponse cochée parmi trois propositions.',
    notes: [
      {
        title: 'À ton rythme',
        text: 'Tu peux lancer le chrono ou prendre tout ton temps.',
        x: 94,
        y: 6.5
      },
      {
        title: 'À toi de jouer !',
        text: 'Trouve le coefficient qui permet de revenir à la première ligne.',
        x: 94,
        y: 52
      }
    ]
  },
  {
    image: '/images/screenshots/bilan.webp',
    title: 'Le bilan',
    icon: 'lucide:trophy',
    alt: 'Fin de la série avec quatre bonnes réponses sur cinq en 27 secondes.',
    notes: [
      {
        title: 'Bravo !',
        text: 'Tu as trouvé quatre bonnes réponses sur cinq, en 27 secondes.',
        x: 66,
        y: 44
      },
      {
        title: 'Encore un effort !',
        text: 'Ouvre la correction pour voir ce qui t’a échappé.',
        x: 85,
        y: 71
      }
    ]
  },
  {
    image: '/images/screenshots/correction.webp',
    title: 'Les corrections',
    icon: 'lucide:pen-line',
    alt: 'Correction détaillée d’un calcul de réduction de 20 % sur un article à 60 €.',
    notes: [
      {
        title: 'Un doute ?',
        text: 'Ouvre une question pour retrouver l’énoncé et ta réponse.',
        x: 92,
        y: 20
      },
      {
        title: 'Le piège des soldes',
        text: 'Les 48 € représentent le prix soldé. La réduction, elle, est de 12 €.',
        x: 98,
        y: 67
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
        x: 57,
        y: 16
      },
      {
        title: 'Un défi de plus ?',
        text: 'Active les calculs enchaînés pour combiner plusieurs opérations.',
        x: 96,
        y: 70
      }
    ]
  }
]

/** A screenshot and its annotations, shared by the gallery and the enlarged view. */
export type GalleryItem = typeof screens[number]
