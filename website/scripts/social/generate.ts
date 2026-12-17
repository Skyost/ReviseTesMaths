/**
 * Draws the sharing images of `public/images/social/` with the current number of questions.
 *
 * Each image starts from a background of this folder, which holds everything but the
 * two lines under the title. Run `pnpm social` after adding or removing questions.
 */
import { readFileSync } from 'node:fs'
import { chromium } from '@playwright/test'
import { bank } from '../../data/bank'

/** The sharing images, with their size and the top of the text under the title. */
const images = [
  { name: 'open-graph', width: 1200, height: 630, top: 399 },
  { name: 'x', width: 1200, height: 600, top: 384 }
]

/** The text and highlight drawn over each background, in the colors of the website. */
const style = `
  @import url('https://fonts.googleapis.com/css2?family=Nunito:wght@900&display=block');
  body { margin: 0; }
  img { display: block; }
  p {
    position: absolute;
    z-index: 0;
    left: 82px;
    margin: 0;
    color: #171a1f;
    font: 900 34px / 46px Nunito, sans-serif;
    letter-spacing: -0.25px;
  }
  mark {
    position: relative;
    background: none;
    color: inherit;
  }
  mark::before {
    position: absolute;
    z-index: -1;
    inset: 55% -8px 2px -7px;
    background: #62dcd0;
    content: '';
    transform: rotate(-1.5deg);
  }
`

const browser = await chromium.launch()
for (const image of images) {
  const page = await browser.newPage({ viewport: { width: image.width, height: image.height } })
  const background = readFileSync(new URL(`${image.name}.png`, import.meta.url)).toString('base64')
  await page.setContent(`
    <style>${style}</style>
    <img src="data:image/png;base64,${background}" alt="">
    <p style="top: ${image.top}px">${bank.questions} questions corrigées<br><mark>du collège au lycée</mark></p>
  `)
  await page.evaluate(() => document.fonts.ready)
  await page.screenshot({ path: new URL(`../../public/images/social/${image.name}.png`, import.meta.url).pathname })
  await page.close()
}
await browser.close()
console.log(`Images de partage générées avec ${bank.questions} questions.`)
