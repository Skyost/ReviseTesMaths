<script setup lang="ts">
import { site } from '~/site/meta'
</script>

<template>
  <div class="stores">
    <a
      class="action apple"
      :href="site.appStore"
    >
      <Icon name="bi:apple" />
      <span>App Store<small>iPhone et iPad</small></span>
    </a>
    <span class="action play">
      <Icon name="bi:google-play" />
      <span>Google Play<small>Bientôt dispo</small></span>
    </span>
  </div>
</template>

<style scoped lang="scss">
.stores {
  container-type: inline-size;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(0.75rem, 2vw, 1.4rem);
  max-width: 28rem;
}

.action {
  padding: 0.62em 0.25em;
  gap: 0.5em;
  text-align: left;
  font-size: clamp(1rem, 5.2cqi, 1.45rem);
  line-height: 1.1;
  letter-spacing: -0.035em;
}

.apple {
  background: var(--sky);
}

.play {
  color: var(--muted);
  background: var(--paper);
  border-style: dashed;
  box-shadow: none;
}

.vue-icon {
  font-size: 1.55em;
}

small {
  display: block;
  margin-top: 0.2rem;
  font-size: max(0.75rem, 0.65em);
  font-weight: var(--bold);
  letter-spacing: normal;
}

@media (width <= $small) {
  .stores {
    margin-inline: auto;
  }
}

@container (width < 20rem) {
  .action {
    flex-direction: column;
    gap: 0.35rem;
    text-align: center;
  }
}
</style>
