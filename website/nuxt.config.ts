import { site } from './app/site/meta'
import { bank } from './data/bank'
import { quiz } from './data/quiz'

export default defineNuxtConfig({
  modules: [
    '@nuxt/eslint',
    '@nuxt/fonts',
    '@nuxt/icon',
    '@nuxtjs/robots',
    '@nuxtjs/sitemap',
    'nuxt-link-checker'
  ],
  app: {
    head: {
      htmlAttrs: { lang: 'fr' },
      link: [
        { rel: 'icon', href: '/favicon.png', type: 'image/png' },
        { rel: 'apple-touch-icon', href: '/images/icone.png' }
      ],
      meta: [
        // The same yellow as `--sun`.
        { name: 'theme-color', content: '#ffda47' },
        { name: 'author', content: site.author }
      ]
    }
  },
  css: [
    '~/assets/app.scss'
  ],
  site: {
    url: site.url,
    name: site.name,
    defaultLocale: 'fr',
    trailingSlash: true
  },
  appConfig: { bank, quiz },
  experimental: { payloadExtraction: 'client' },
  compatibilityDate: '2026-12-01',
  vite: {
    css: {
      preprocessorOptions: {
        // Shares the breakpoints with every style block.
        scss: { additionalData: '@use "~/assets/breakpoints" as *;\n' }
      }
    }
  },
  hooks: {
    /** Prevents speculative downloads of optional scripts, including Nuxt Icon’s SVG renderer. */
    'build:manifest'(manifest) {
      for (const chunk of Object.values(manifest)) {
        if (chunk.resourceType === 'script') chunk.prefetch = false
      }
    }
  },
  eslint: { config: { stylistic: true } },
  fonts: {
    provider: 'google',
    defaults: { subsets: ['latin'], styles: ['normal'] },
    families: [
      { name: 'Luckiest Guy', weights: [400], global: true },
      { name: 'Caveat', weights: [700], global: true },
      { name: 'Nunito', weights: ['200 1000'], global: true }
    ]
  },
  icon: {
    provider: 'none',
    class: 'vue-icon',
    clientBundle: { scan: { globInclude: ['**/*.{vue,ts}'] } }
  },
  sitemap: { zeroRuntime: true }
})
