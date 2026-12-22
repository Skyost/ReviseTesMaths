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

h2 {
  font-size: clamp(2rem, 4vw, 3.55rem);
}

p {
  margin: 1rem auto 1.65rem;
  max-width: 31rem;
  font-size: clamp(1.04rem, 1.5vw, 1.13rem);
  line-height: 1.45;
  text-wrap: balance;
}

.stores {
  margin-inline: auto;
}
</style>
