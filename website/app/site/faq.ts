import { site } from './meta'

/** A piece of answer: plain text, or a link. */
export type FaqPart = string | { text: string, href: string }

/** A question of the FAQ, with its answer. */
export interface FaqEntry {
  question: string
  answer: FaqPart[]
}

/**
 * Builds the questions of the FAQ.
 * @param grades The listed grades, such as « sixième, cinquième et première STMG ».
 */
export function faq(grades: string): FaqEntry[] {
  const lessons = { text: 'Mes cours de maths', href: site.lessons }
  return [
    {
      question: 'Est-ce qu’il faut créer un compte ?',
      answer: ['Non. Tu choisis ta classe et tu peux commencer. Tu n’as pas besoin de donner ton nom, ton adresse e-mail ou le nom de ton établissement. L’appli ne contient aucune publicité.']
    },
    {
      question: 'Quelles classes sont disponibles ?',
      answer: [`Les chapitres suivent les cours de ${grades} de `, lessons, '. Pour les automatismes, tu peux choisir un niveau de la sixième à la terminale, indépendamment de ta classe.']
    },
    {
      question: 'Comment réviser sans connexion ?',
      answer: ['Connecte-toi une première fois pour télécharger les questions de ta classe. Les figures, les tableaux et les corrections restent ensuite sur ton appareil. Pour les mettre à jour, retrouve une connexion et choisis « Synchroniser maintenant » dans les paramètres.']
    },
    {
      question: 'Puis-je écrire mes propres questions ?',
      answer: ['Oui. Dans « Questions personnalisées », crée une série puis ajoute des questions à choix, des réponses à saisir, des vrai ou faux ou des associations. Tu peux écrire des formules et une correction, puis t’entraîner comme avec un chapitre. Choisis « Exporter la série » pour la partager. Pour importer un fichier ou sauvegarder toute ta progression, ouvre « Mes données » dans les paramètres.']
    },
    {
      question: 'Comment suivre mes progrès ?',
      answer: ['À la fin de chaque série, tu peux relire chaque correction. Les applaudissements comptent tes bonnes réponses et les flammes indiquent combien de jours de suite tu as révisé. Tu peux masquer ces scores dans les paramètres.']
    },
    {
      question: 'À quoi servent les pastilles de couleur ?',
      answer: ['Une pastille verte indique que ta dernière révision est encore récente. Dès qu’une pastille devient rouge, la révision du jour apparaît sur l’accueil et regroupe les chapitres à revoir. Plus tu as eu de bonnes réponses, plus l’appli attend avant de te proposer de revoir ce chapitre. Active les rappels de révision dans les paramètres pour recevoir une notification à l’heure de ton choix.']
    },
    {
      question: 'Qui a créé l’appli ?',
      answer: [
        `C’est le projet de ${site.author}, professeur agrégé de mathématiques et auteur de `,
        lessons,
        '. Tu as remarqué une erreur dans un exercice ? ',
        { text: 'Envoie un message', href: site.contact },
        ' en précisant la classe et le chapitre.'
      ]
    }
  ]
}
