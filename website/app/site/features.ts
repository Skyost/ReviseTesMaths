/** A highlight of the home page. */
export interface Feature {
  icon: string
  title: string
  text: string
  /** The background of the icon stamp. */
  color: string
  /** The rotation of the icon stamp, in degrees. */
  tilt: number
}

/**
 * Builds the highlights of the home page.
 * @param bank The totals of the question bank.
 * @param bank.chapters The number of chapters, such as « 80 ».
 * @param bank.questions The number of questions, such as « 3 200 ».
 */
export function features(bank: { chapters: string, questions: string }): Feature[] {
  return [
    {
      icon: 'lucide:book-open',
      title: `${bank.chapters} chapitres`,
      text: 'Choisis ta classe, ton chapitre et le nombre de questions de ta série.',
      color: 'var(--aqua)',
      tilt: -6
    },
    {
      icon: 'lucide:list-checks',
      title: `${bank.questions} questions`,
      text: 'Alterne questions rapides et problèmes plus longs. Relis le corrigé après chaque série.',
      color: 'var(--sun)',
      tilt: 6
    },
    {
      icon: 'lucide:calculator',
      title: 'Calcul mental',
      text: 'Choisis les opérations et les nombres, puis lance le chrono si tu veux gagner en vitesse.',
      color: '#ff8977',
      tilt: -6
    },
    {
      icon: 'lucide:zap',
      title: 'Automatismes',
      text: 'De la sixième à la terminale, travaille tes réflexes avec des exercices variés à chaque série.',
      color: '#92d3fc',
      tilt: 6
    },
    {
      icon: 'lucide:pencil-line',
      title: 'Tes questions',
      text: 'Écris tes propres questions, avec formules et correction, pour préparer un contrôle.',
      color: '#c3b4fc',
      tilt: -6
    },
    {
      icon: 'lucide:bell',
      title: 'Rappels',
      text: 'Reçois une notification quand un chapitre est à réviser, à l’heure de ton choix.',
      color: '#b6e37a',
      tilt: 6
    }
  ]
}
