import { readFileSync } from 'node:fs'
import { parse } from 'yaml'
import { grades } from './questions'

/** Paths relative to the app's question bank, without the YAML extension, in quiz order. */
const examples = [
  'sixieme/espace-temps/27',
  'quatrieme/nombres-relatifs/16',
  'quatrieme/solides/11'
]

/** Fields read from each YAML question when building the demo. */
interface ChoiceQuestion {
  type: string
  text: string
  choices: string[]
  /** One-based positions in the original list of choices. The demo requires exactly one. */
  answers: number[]
  explanation: string
}

/**
 * Prepares a question, choice or explanation for display as plain French text.
 * Only select examples whose LaTeX delimiters enclose plain numbers.
 */
function plain(text: string) {
  return text.replaceAll('$', '').replaceAll('\'', '’').replaceAll(' ?', '\u202f?')
}

/**
 * Builds the mini-quiz when Nuxt loads its configuration, independently of the compiled API.
 * Each item stores the correct answer by its displayed text so the choices can rotate
 * without changing how the component checks the answer.
 */
export const quiz = examples.map((id, index) => {
  const file = new URL(`${id}.yaml`, grades)
  const question: ChoiceQuestion = parse(readFileSync(file, 'utf8'))
  if (question.type !== 'choice' || question.answers.length !== 1) {
    throw new Error(`Expected a single-choice question in ${id}`)
  }
  if ('variables' in question) {
    throw new Error(`The website quiz requires a question without variables in ${id}`)
  }
  const choices = question.choices.map(plain)
  const answer = choices[question.answers[0]! - 1]!
  const start = (index + 1) % choices.length
  return {
    text: plain(question.text),
    choices: [...choices.slice(start), ...choices.slice(0, start)],
    answer,
    explanation: plain(question.explanation)
  }
})
