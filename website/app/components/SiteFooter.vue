<script setup lang="ts">
import { site } from '~/site/meta'
</script>

<template>
  <footer class="wrap">
    <span>© {{ site.author }}</span>
    <a :href="site.contact">Contact</a>
    <NuxtLink to="/confidentialite/">Politique de confidentialité</NuxtLink>
    <NuxtLink to="/conditions/">Conditions d’utilisation</NuxtLink>
    <a href="#haut">
      Haut de page
      <Icon
        name="lucide:arrow-up"
        size="18"
      />
    </a>
  </footer>
</template>

<style scoped lang="scss">
footer {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  align-items: center;
  gap: 1.25rem;
  padding-block: 2rem;
  font-size: 0.97rem;
}

a {
  text-decoration: none;

  &:hover {
    text-decoration: underline;
  }
}

@media (width <= 47rem) {
  footer {
    flex-direction: column;
  }
}
</style>
