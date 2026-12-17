<script setup lang="ts">
import { anchors } from '~/site/meta'
</script>

<template>
  <a
    class="skip"
    :href="`#${anchors.content}`"
  >Aller au contenu</a>
  <SiteHeader />
  <main :id="anchors.content">
    <NuxtPage />
  </main>
  <SiteFooter />
</template>
