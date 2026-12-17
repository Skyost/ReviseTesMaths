<script setup lang="ts">
import { anchors, site } from '~/site/meta'
</script>

<template>
  <section
    :id="anchors.download"
    aria-labelledby="sortie"
  >
    <div class="wrap">
      <h2 id="sortie">
        Bientôt disponible&#8239;!
      </h2>
      <p>En attendant la sortie sur les stores, tu peux suivre les versions de l’appli sur GitHub ou explorer son code.</p>
      <div class="links">
        <a
          :href="`${site.github}/releases`"
          class="action"
        >
          <Icon
            name="bi:github"
            size="21"
          />
          Versions GitHub
        </a>
        <a
          :href="site.github"
          class="code"
        >
          <Icon
            name="lucide:code-xml"
            size="22"
          />
          Code source
        </a>
      </div>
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

.links {
  justify-content: center;
  gap: clamp(1.45rem, 2.5vw, 1.8rem);
}

.code {
  display: flex;
  align-items: center;
  gap: 0.55rem;
}
</style>
