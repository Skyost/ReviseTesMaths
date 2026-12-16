<script setup lang="ts">
import { site } from '~/site/meta'

const route = useRoute()
const canonical = computed(() => new URL(route.path.endsWith('/') ? route.path : route.path + '/', site.url).href)

useHead({
  titleTemplate: title => title ? `${title} | ${site.name}` : site.name,
  link: [{ rel: 'canonical', href: canonical }]
})
useSeoMeta({
  description: site.description,
  ogType: 'website',
  ogLocale: 'fr_FR',
  ogSiteName: site.name,
  ogUrl: canonical,
  ogTitle: site.name,
  ogDescription: site.description,
  ogImage: `${site.url}/images/partage.png`,
  ogImageWidth: 1200,
  ogImageHeight: 630,
  ogImageAlt: 'Révise tes maths, du collège au lycée',
  twitterCard: 'summary_large_image'
})
</script>

<template>
  <a
    class="skip"
    href="#contenu"
  >Aller au contenu</a>
  <SiteHeader />
  <main id="contenu">
    <NuxtPage />
  </main>
  <SiteFooter />
</template>
