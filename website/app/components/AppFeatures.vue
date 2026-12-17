<script setup lang="ts">
import { features } from '~/site/features'

const { bank } = useAppConfig()
</script>

<template>
  <section
    id="fonctionnalites"
    aria-label="Fonctionnalités"
  >
    <div class="wrap">
      <div
        v-for="feature of features(bank)"
        :key="feature.title"
      >
        <span
          class="stamp"
          :style="{ backgroundColor: feature.color, rotate: `${feature.tilt}deg` }"
        >
          <Icon
            :name="feature.icon"
            size="30"
          />
        </span>
        <h2>{{ feature.title }}</h2>
        <p>{{ feature.text }}</p>
      </div>
    </div>
  </section>
</template>

<style scoped lang="scss">
section {
  background: white;
  border-block: var(--line);
  padding-block: clamp(2.2rem, 3.8vw, 3.65rem);
}

.wrap {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 2.5rem;
}

.stamp {
  display: inline-grid;
  place-items: center;
  width: 3.55rem;
  aspect-ratio: 1;
  border: var(--line);
  border-radius: 0.95rem;
  box-shadow: 2px 3px var(--ink);
}

h2 {
  margin-block: 1.25rem 0.45rem;
  font: 950 1.45rem/1.2 Nunito, sans-serif;
  letter-spacing: -0.035em;
}

p {
  font-size: 1.04rem;
}

@media (width <= 62rem) {
  .wrap {
    grid-template-columns: repeat(2, 1fr);
  }
}

@media (width <= 36rem) {
  .wrap {
    grid-template-columns: 1fr;
    gap: 1.65rem;

    > div {
      display: grid;
      gap: 0.35rem 1.35rem;
      grid-template-columns: auto 1fr;
    }
  }

  .stamp {
    grid-row: span 2;
    width: 3rem;
    margin-top: 0.2rem;
  }

  h2 {
    margin: 0;
  }
}
</style>
