import { readFileSync } from 'node:fs'
import { parse } from 'yaml'

// Build the demo from the same sources as the app, even before compiling the API.
const examples = [
  'sixieme/espace-temps/27',
  'quatrieme/nombres-relatifs/10',
  'quatrieme/solides/11'
]

interface ChoiceQuestion {
  type: string
  text: string
  choices: string[]
  answers: number[]
  explanation: string
}

// The examples use plain numbers inside the app's LaTeX delimiters.
function plain(text: string) {
  return text.replaceAll('$', '').replaceAll('\'', '’').replaceAll(' ?', '\u202f?')
}

export const quiz = examples.map((id, index) => {
  const file = new URL(`../../questions/${id}.yaml`, import.meta.url)
  const question: ChoiceQuestion = parse(readFileSync(file, 'utf8'))
  if (question.type !== 'choice' || question.answers.length !== 1) {
    throw new Error(`Expected a single-choice question in ${id}`)
  }
  const choices = question.choices.map(plain)
  // Answers are numbered from 1. Vary the position of the correct answer.
  const answer = choices[question.answers[0]! - 1]!
  const start = (index + 1) % choices.length
  return {
    text: plain(question.text),
    choices: [...choices.slice(start), ...choices.slice(0, start)],
    answer,
    explanation: plain(question.explanation)
  }
})
