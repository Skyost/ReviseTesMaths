/** Site identity and public links shared by Nuxt, page metadata and components. */
export const site = {
  name: 'Révise tes maths',
  /** Production origin without a trailing slash, used to build absolute page and image URLs. */
  url: 'https://revise.mes-cours-de-maths.fr',
  author: 'Hugo Delaunay',
  contact: 'https://skyost.eu/fr/#contact',
  lessons: 'https://mes-cours-de-maths.fr/',
  appStore: 'https://apps.apple.com/app/id6848731253',
  googlePlay: 'https://play.google.com/store/apps/details?id=fr.skyost.revisetesmaths',
  github: 'https://github.com/Skyost/ReviseTesMaths'
}

/**
 * Describes the site for search engines and social cards.
 * @param questions The number of questions, such as « 3 200 ».
 */
export function describeSite(questions: string) {
  return `Du collège au lycée, entraîne-toi avec ${questions} questions corrigées, du calcul mental et des automatismes. Même hors ligne, sans compte ni publicité.`
}

/** Anchors of the home page sections, shared by the sections, their links and the tests. */
export const anchors = {
  top: 'haut',
  content: 'contenu',
  features: 'fonctionnalites',
  gallery: 'captures',
  quiz: 'quiz',
  faq: 'faq',
  download: 'telechargement'
}

/** Sections listed in the main menu, in page order. The download link follows them. */
export const menu = [
  { anchor: anchors.features, label: 'Fonctionnalités' },
  { anchor: anchors.gallery, label: 'Captures d’écran' },
  { anchor: anchors.quiz, label: 'Mini-quiz' },
  { anchor: anchors.faq, label: 'FAQ' }
]
