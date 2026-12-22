<script setup lang="ts">
const props = defineProps<{
  /** The page title. */
  title: string
  /** The page description, for search engines and social cards. */
  description: string
  /** The date of the last update, such as `2026-12-17`. */
  updated: string
}>()

usePageHead({ title: props.title, description: props.description })

/** The date of the last update, written the French way. */
const updatedText = new Intl.DateTimeFormat('fr-FR', { dateStyle: 'long', timeZone: 'UTC' }).format(new Date(props.updated))
</script>

<template>
  <article>
    <NuxtLink to="/">
      <Icon name="lucide:arrow-left" />
      Retour à l’accueil
    </NuxtLink>
    <h1>{{ title }}</h1>
    <p>Dernière mise à jour le <time :datetime="updated">{{ updatedText }}</time>.</p>
    <slot />
  </article>
</template>

<style scoped lang="scss">
article {
  width: min(100% - 2 * var(--gutter), 47rem);
  margin: var(--space) auto;
  overflow-wrap: anywhere;
}

h1 {
  margin-block: var(--gap-xl) var(--gap-s);
}

:slotted(h2) {
  margin-block: var(--gap-xl) var(--gap-xs);
  font: var(--heavy) var(--font-xl) / 1.2 var(--text);
}

:slotted(p + p) {
  margin-top: var(--gap-s);
}

a,
:slotted(a) {
  color: var(--teal);
}
</style>
