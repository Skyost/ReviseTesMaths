/** Site identity and public links shared by Nuxt, page metadata and components. */
export const site = {
  name: 'Révise tes maths',
  description: 'Du collège au lycée, entraîne-toi avec 3 200 questions corrigées, du calcul mental et des automatismes. Même hors ligne, sans compte ni publicité.',
  /** Production origin without a trailing slash, used to build absolute page and image URLs. */
  url: 'https://revise.mes-cours-de-maths.fr',
  author: 'Hugo Delaunay',
  contact: 'https://skyost.eu/fr/#contact',
  lessons: 'https://mes-cours-de-maths.fr/',
  github: 'https://github.com/Skyost/ReviseTesMaths'
}

/**
 * Describes the site for search engines and social cards.
 * @param questions The number of questions, such as « 3 200 ».
 */
export function describeSite(questions: string) {
  return `Du collège au lycée, entraîne-toi avec ${questions} questions corrigées, du calcul mental et des automatismes. Même hors ligne, sans compte ni publicité.`
}
