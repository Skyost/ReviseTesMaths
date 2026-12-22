<script setup lang="ts">
import { features } from '~/site/features'
import { anchors } from '~/site/meta'

const { bank } = useAppConfig()
</script>

<template>
  <section
    :id="anchors.features"
    aria-label="Fonctionnalités"
  >
    <div class="wrap">
      <div
        v-for="feature of features(bank)"
        :key="feature.title"
      >
        <span
          class="stamp"
          :style="{ backgroundColor: feature.color }"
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
  padding-block: var(--space-s);
}

.wrap {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 2.5rem;
}

/* The stamps lean left and right in turn. */
.stamp {
  display: inline-grid;
  place-items: center;
  width: 3.55rem;
  aspect-ratio: 1;
  border: var(--line);
  border-radius: var(--radius);
  box-shadow: var(--shadow-s);
  rotate: -6deg;

  div:nth-child(even) > & {
    rotate: 6deg;
  }
}

h2 {
  margin-block: var(--gap-m) var(--gap-xs);
  font: var(--heavy) var(--font-xl) / 1.2 var(--text);
  letter-spacing: -0.035em;
}

p {
  font-size: var(--font-s);
}

@media (width <= $medium) {
  .wrap {
    grid-template-columns: repeat(2, 1fr);
  }
}

@media (width <= $mobile) {
  .wrap {
    grid-template-columns: 1fr;
    gap: var(--gap-l);

    > div {
      display: grid;
      gap: var(--gap-2xs) var(--gap-l);
      grid-template-columns: auto 1fr;
    }
  }

  .stamp {
    grid-row: span 2;
    width: 3rem;
    margin-top: var(--gap-2xs);
  }

  h2 {
    margin: 0;
  }
}
</style>
