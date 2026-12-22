import { expect, test } from '@playwright/test'
import { anchors, site } from '../app/site/meta'
import { screenSize } from '../app/site/screens'
import { bank } from '../data/bank'

const domain = site.url

test.use({ reducedMotion: 'reduce' })

test('the generated page loads its fonts, icons and captures locally', async ({ page, baseURL }) => {
  const issues: string[] = []
  page.on('pageerror', error => issues.push(error.message))
  page.on('console', (message) => {
    if (message.type() === 'error' || /hydration|failed to load icon/i.test(message.text())) issues.push(message.text())
  })
  page.on('response', (response) => {
    if (!response.url().startsWith(baseURL!) || response.status() >= 400) issues.push(response.url())
  })

  await page.goto('/')
  await expect(page.locator('html')).toHaveAttribute('lang', 'fr')
  await expect(page.locator('h1')).toHaveText(/Révise tes maths/)
  await expect(page.locator('link[rel=canonical]')).toHaveAttribute('href', domain + '/')
  await expect(page.locator('nav .vue-icon')).toBeVisible()
  await page.evaluate(() => document.fonts.ready)
  const fonts = await page.evaluate(() => [...document.fonts].filter(font => font.status === 'loaded').map(font => font.family))
  expect(fonts).toEqual(expect.arrayContaining(['Nunito', 'Luckiest Guy', 'Caveat']))

  await page.getByRole('link', { name: 'Téléchargement' }).click()
  const download = page.locator(`#${anchors.download}`)
  await expect(download).toBeInViewport()
  await expect(download.getByRole('heading')).toHaveText(/Télécharge l’appli/)
  for (const section of [page.locator('.hero'), download]) {
    await expect(section.getByRole('link', { name: /App Store/ })).toHaveAttribute('href', site.appStore)
    await expect(section.getByText('Google Play')).toContainText('Bientôt dispo')
    await expect(section.getByRole('link', { name: /Google Play/ })).toHaveCount(0)
  }
  const footer = page.locator('footer')
  await expect(footer.getByRole('link', { name: /Code source sur GitHub/ })).toHaveAttribute('href', site.github)
  await expect(footer.getByText('Mes cours de maths')).toHaveAttribute('href', 'https://mes-cours-de-maths.fr/')
  await expect(footer.getByText('Me contacter')).toHaveAttribute('href', 'https://skyost.eu/fr/#contact')
  await footer.getByRole('link', { name: 'Haut de page' }).click()
  await expect(page.locator(`#${anchors.top}`)).toBeInViewport()

  const gallery = page.locator(`#${anchors.gallery}`)
  const choices = gallery.getByRole('group').getByRole('button')
  await expect(choices).toHaveCount(6)
  await expect(choices.nth(1)).toHaveAttribute('aria-pressed', 'true')
  const capture = gallery.getByRole('link')
  for (const [index, image] of ['niveaux', 'chapitres', 'figure', 'bilan', 'correction', 'mental'].entries()) {
    await choices.nth(index).click()
    await expect(choices.nth(index)).toHaveAttribute('aria-pressed', 'true')
    await expect(capture).toHaveAttribute('href', `/images/screenshots/${image}.webp`)
    await expect(capture.locator('img')).toHaveAttribute('src', `/images/screenshots/${image}.webp`)
    await expect(capture.locator('img')).toHaveJSProperty('naturalWidth', screenSize.width)
    await expect(gallery.getByRole('heading', { level: 3 })).toHaveCount(2)
  }
  expect(issues).toEqual([])
})

test('social cards are available without JavaScript and reference correctly sized images', async ({ browser, baseURL }) => {
  const page = await browser.newPage({ baseURL, javaScriptEnabled: false })
  for (const [path, title] of [
    ['/', 'Révise tes maths !'],
    ['/conditions/', 'Conditions d’utilisation | Révise tes maths'],
    ['/confidentialite/', 'Politique de confidentialité | Révise tes maths']
  ] as const) {
    await page.goto(path)
    await expect(page).toHaveTitle(title)
    const description = await page.locator('meta[name="description"]').getAttribute('content')
    expect(description).toBeTruthy()
    for (const [attribute, prefix, image] of [
      ['property', 'og', 'open-graph.png'],
      ['name', 'twitter', 'x.png']
    ]) {
      const meta = (key: string) => page.locator(`meta[${attribute}="${prefix}:${key}"]`)
      await expect(meta('title')).toHaveAttribute('content', title)
      await expect(meta('description')).toHaveAttribute('content', description!)
      await expect(meta('url')).toHaveAttribute('content', domain + path)
      await expect(meta('image')).toHaveAttribute('content', `${domain}/images/social/${image}`)
      await expect(meta('image:alt')).toHaveAttribute('content', new RegExp(`Révise tes maths ! ${bank.questions} questions corrigées`))
    }
    await expect(page.locator('meta[name="twitter:card"]')).toHaveAttribute('content', 'summary_large_image')
  }
  await page.setContent('<img src="/images/social/open-graph.png" alt=""><img src="/images/social/x.png" alt="">')
  const sizes = await page.evaluate(() => Array.from(document.images, image => [image.naturalWidth, image.naturalHeight]))
  expect(sizes).toEqual([[1200, 630], [1200, 600]])
  await page.close()
})

test('the mobile menu, FAQ and gallery work with a narrow viewport', async ({ page }) => {
  await page.setViewportSize({ width: 320, height: 720 })
  await page.goto('/')
  const menu = page.getByRole('button', { name: /le menu/ })
  await menu.click()
  await page.keyboard.press('Escape')
  await expect(menu).toHaveAttribute('aria-expanded', 'false')
  await menu.click()
  await page.mouse.click(10, 620)
  await expect(menu).toHaveAttribute('aria-expanded', 'false')
  await menu.click()
  await page.getByRole('link', { name: 'Captures d’écran' }).click()
  await expect(page.locator(`#${anchors.gallery}`)).toBeInViewport()
  await expect(menu).toHaveAttribute('aria-expanded', 'false')
  const gallery = page.locator(`#${anchors.gallery}`)
  const previous = gallery.getByRole('button', { name: 'Capture précédente' })
  const next = gallery.getByRole('button', { name: 'Capture suivante' })
  await expect(gallery.getByText(/Garde la flamme/)).toBeVisible()
  await previous.click()
  await previous.click()
  await expect(gallery.getByText('6 / 6').filter({ visible: true })).toBeVisible()
  await expect(gallery.getByText(/Un défi de plus/)).toBeVisible()
  await next.click()
  await next.click()
  const trigger = gallery.getByRole('link', { name: /Agrandir/ })
  await expect(trigger).toHaveAttribute('href', '/images/screenshots/chapitres.webp')
  await trigger.click()
  const dialog = page.getByRole('dialog')
  await expect(dialog).toBeVisible()
  await expect(dialog.locator('img')).toHaveJSProperty('naturalWidth', screenSize.width)
  await expect(dialog.getByText('2 / 6')).toBeVisible()
  await page.keyboard.press('ArrowRight')
  await expect(dialog.getByText('3 / 6')).toBeVisible()
  await dialog.getByRole('button', { name: 'Capture précédente' }).click()
  await expect(dialog.getByText('2 / 6')).toBeVisible()
  await page.keyboard.press('Escape')
  await expect(dialog).toBeHidden()
  await expect(trigger).toBeFocused()
  await page.getByText('Comment réviser sans connexion', { exact: false }).click()
  await expect(page.getByText(/Synchroniser maintenant/)).toBeVisible()
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBe(320)
})

test('the quiz explains mistakes, scores each question once and restarts', async ({ page }) => {
  await page.goto('/')
  await page.getByRole('link', { name: 'Essayer le quiz' }).click()
  const quiz = page.locator(`#${anchors.quiz}`)
  await expect(quiz).toBeInViewport()
  await quiz.getByText('17 h 25').click()
  await expect(quiz.getByRole('status')).toContainText('17 h 15')
  await expect(quiz.getByText('17 h 15', { exact: true })).toBeDisabled()
  await quiz.getByText('Question suivante').click()
  await quiz.getByText('Négatif', { exact: true }).click()
  await expect(quiz.getByRole('status')).toContainText('Bonne réponse')
  await quiz.getByText('Question suivante').click()
  await quiz.getByText('Un cône', { exact: true }).click()
  await quiz.getByText('Voir mon score').click()
  await expect(quiz.getByRole('heading', { name: /Ton score/ })).toContainText('2 / 3')
  await quiz.getByText('Recommencer').click()
  await expect(quiz.getByText('Question 1 sur 3')).toBeVisible()
  await expect(quiz.getByRole('status')).toBeEmpty()
  await expect(quiz.getByText('17 h 15', { exact: true })).toBeEnabled()
})

test('links between the site and legal pages keep the right title and canonical URL', async ({ page }) => {
  await page.goto('/')
  await page.locator('footer').getByText('Conditions d’utilisation').click()
  await expect(page).toHaveTitle(/Conditions d’utilisation/)
  const canonical = page.locator('link[rel=canonical]')
  await expect(canonical).toHaveAttribute('href', domain + '/conditions/')
  await page.locator('article').getByText('politique de confidentialité').click()
  await expect(page).toHaveTitle(/Politique de confidentialité/)
  await expect(canonical).toHaveAttribute('href', domain + '/confidentialite/')
  await page.getByText('Retour à l’accueil').click()
  await expect(page).toHaveTitle('Révise tes maths !')
  await expect(page.locator('meta[property="og:title"]')).toHaveAttribute('content', 'Révise tes maths !')
  await expect(page.locator('meta[name="twitter:title"]')).toHaveAttribute('content', 'Révise tes maths !')
  await expect(canonical).toHaveAttribute('href', domain + '/')
  await page.locator(`#${anchors.quiz}`).getByText('17 h 15', { exact: true }).click()
  await expect(page.getByRole('status')).toContainText('Bonne réponse')
})

test('the legal pages have direct URLs and render without JavaScript', async ({ browser, baseURL }) => {
  const page = await browser.newPage({ baseURL, javaScriptEnabled: false })
  for (const [path, title] of [
    ['/confidentialite/', 'Politique de confidentialité'],
    ['/conditions/', 'Conditions d’utilisation']
  ] as const) {
    await page.goto('/')
    await page.locator('footer').getByText(title).click()
    await expect(page).toHaveURL(path)
    await expect(page.locator('link[rel=canonical]')).toHaveAttribute('href', domain + path)
    await expect(page.getByRole('heading', { level: 1 })).toHaveText(title)
    await page.getByText('Retour à l’accueil').click()
    await expect(page).toHaveURL('/')
  }
  await page.close()
})
