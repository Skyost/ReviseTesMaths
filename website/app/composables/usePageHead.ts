import { describeSite, site } from '~/site/meta'

/**
 * Page-specific overrides for {@link usePageHead}.
 */
interface PageHead {
  /** Page title without the site name. Omit it to use the home page title. */
  title?: string
  /** Description shared by search engines and social cards. Defaults to the description of the site. */
  description?: string
}

/**
 * Sets the page title, description and canonical URL, plus metadata for Open Graph and X cards.
 * The canonical and sharing URLs follow the route path, with a trailing slash and
 * no query string or fragment. All pages use the same pair of social images.
 *
 * @param options Page-specific title and description. Omit both to use the home page defaults.
 * @example
 * usePageHead()
 *
 * @example
 * usePageHead({
 *   title: 'Conditions d’utilisation',
 *   description: 'Les conditions d’utilisation de l’application.'
 * })
 */
export function usePageHead(options: PageHead = {}) {
  const { questions } = useAppConfig().bank
  const { title, description = describeSite(questions) } = options
  const route = useRoute()
  const canonical = computed(() => new URL(route.path.endsWith('/') ? route.path : route.path + '/', site.url).href)
  const pageTitle = title ? `${title} | ${site.name}` : `${site.name} !`
  const imageAlt = `Révise tes maths ! ${questions} questions corrigées du collège au lycée. Un téléphone affiche la révision du jour en seconde.`

  useHead({
    link: [{ rel: 'canonical', href: canonical }],
    meta: [{ name: 'twitter:url', content: canonical }]
  })
  useSeoMeta({
    title: pageTitle,
    description,
    ogType: 'website',
    ogLocale: 'fr_FR',
    ogSiteName: site.name,
    ogUrl: canonical,
    ogTitle: pageTitle,
    ogDescription: description,
    ogImage: `${site.url}/images/social/open-graph.png`,
    ogImageType: 'image/png',
    ogImageWidth: 1200,
    ogImageHeight: 630,
    ogImageAlt: imageAlt,
    twitterCard: 'summary_large_image',
    twitterSite: '@Skyost',
    twitterCreator: '@Skyost',
    twitterTitle: pageTitle,
    twitterDescription: description,
    twitterImage: `${site.url}/images/social/x.png`,
    twitterImageAlt: imageAlt
  })
}
