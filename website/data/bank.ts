import { readdirSync, readFileSync } from 'node:fs'
import { parse } from 'yaml'

/** The grades of the app's question bank, read from the YAML sources. */
const root = new URL('../../questions/donnees/classes/', import.meta.url)

/** Fields read from each `grade.yaml`. */
interface GradeFile {
  name: string
  order?: number
  listed?: boolean
}

/** Returns the subfolders of `url` that contain `file`. */
function folders(url: URL, file: string) {
  return readdirSync(url, { withFileTypes: true })
    .filter(entry => entry.isDirectory() && readdirSync(new URL(`${entry.name}/`, url)).includes(file))
    .map(entry => new URL(`${entry.name}/`, url))
}

/** The grades listed in the app, in course order, with their chapter and question counts. */
const grades = folders(root, 'grade.yaml')
  .map((url) => {
    const grade: GradeFile = parse(readFileSync(new URL('grade.yaml', url), 'utf8'))
    const chapters = folders(url, 'chapter.yaml')
    const questions = chapters.reduce((count, chapter) => count + readdirSync(chapter).filter(file => file.endsWith('.yaml') && file !== 'chapter.yaml').length, 0)
    return { ...grade, chapters: chapters.length, questions }
  })
  .filter(grade => grade.listed !== false)
  .sort((a, b) => (a.order ?? 1000) - (b.order ?? 1000))

/** Writes a number the French way, with a narrow no-break space between thousands. */
const number = new Intl.NumberFormat('fr-FR')

/** Lists names the French way: « a, b et c ». */
const list = new Intl.ListFormat('fr-FR', { type: 'conjunction' })

/**
 * Totals shown on the website, computed when Nuxt loads its configuration
 * so they follow the question bank.
 */
export const bank = {
  /** The number of questions in the listed grades, such as « 3 200 ». */
  questions: number.format(grades.reduce((count, grade) => count + grade.questions, 0)),
  /** The number of chapters in the listed grades. */
  chapters: number.format(grades.reduce((count, grade) => count + grade.chapters, 0)),
  /** The first and last grades, in lower case, such as « sixième » and « première STMG ». */
  first: lower(grades[0]!.name),
  last: lower(grades.at(-1)!.name),
  /** All the grades, such as « sixième, cinquième et première STMG ». */
  grades: list.format(grades.map(grade => lower(grade.name)))
}

/** Lowers the first letter of a grade name, keeping acronyms such as STMG. */
function lower(name: string) {
  return name.charAt(0).toLowerCase() + name.slice(1)
}
