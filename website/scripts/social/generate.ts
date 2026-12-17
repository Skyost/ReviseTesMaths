/**
 * Draws the sharing images of `public/images/social/` with the current home screen
 * and question count. Run `pnpm social` when either changes.
 */
import { readFileSync } from 'node:fs'
import { chromium } from '@playwright/test'
import { bank } from '../../data/bank'

/** The size, text position and phone screen width in each background. */
const images = [
  { name: 'open-graph', width: 1200, height: 630, top: 399, screen: 222 },
  { name: 'x', width: 1200, height: 600, top: 384, screen: 214 }
]

const home = readFileSync(new URL('../../public/images/screenshots/chapitres.webp', import.meta.url)).toString('base64')

/** Fit the home screen inside the illustrated phone and highlight the subtitle. */
const style = `
  @import url('https://fonts.googleapis.com/css2?family=Nunito:wght@900&display=block');
  body { margin: 0; }
  img { display: block; }
  .phone {
    position: absolute;
    left: 875px;
    top: 50%;
    transform: translate(-50%, -50%) rotate(8deg);
    aspect-ratio: 222 / 456;
    border-radius: 10% / 5%;
    background: #fffcf4 url(data:image/webp;base64,${home}) center 13px / 100% auto no-repeat;
  }
  .phone::before {
    content: '';
    position: absolute;
    left: 48%;
    top: 1%;
    width: 4%;
    aspect-ratio: 1;
    border-radius: 50%;
    background: #101013;
  }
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
    <div class="phone" style="width: ${image.screen}px"></div>
    <p style="top: ${image.top}px">${bank.questions} questions corrigées<br><mark>du collège au lycée</mark></p>
  `)
  await page.evaluate(() => document.fonts.ready)
  await page.screenshot({ path: new URL(`../../public/images/social/${image.name}.png`, import.meta.url).pathname })
  await page.close()
}
await browser.close()
console.log(`Images de partage générées avec ${bank.questions} questions.`)
