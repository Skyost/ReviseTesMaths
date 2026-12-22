<script setup lang="ts">
import { anchors } from '~/site/meta'
</script>

<template>
  <section
    :id="anchors.download"
    aria-labelledby="sortie"
  >
    <div class="wrap">
      <h2 id="sortie">
        Télécharge l’appli&#8239;!
      </h2>
      <p>Choisis ta classe et lance ta première série, sans compte ni publicité.</p>
      <StoreLinks />
    </div>
  </section>
</template>

<style scoped lang="scss">
section {
  padding-block: var(--space-s);
  background: var(--sun);
  border-top: var(--line);
  text-align: center;
}

p {
  margin: var(--gap-m) auto var(--gap-l);
  max-width: 31rem;
  line-height: 1.45;
  text-wrap: balance;
}

.stores {
  margin-inline: auto;
}
</style>
