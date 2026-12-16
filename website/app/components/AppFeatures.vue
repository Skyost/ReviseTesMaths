<script setup lang="ts">
/** Home page highlights. The chapter and question counts are maintained here by hand. */
const features = [
  {
    icon: 'lucide:book-open',
    title: '80 chapitres',
    text: 'Choisis ta classe, ton chapitre et le nombre de questions de ta série.'
  },
  {
    icon: 'lucide:list-checks',
    title: '3 200 questions',
    text: 'Alterne questions rapides et problèmes plus longs. Relis le corrigé après chaque série.'
  },
  {
    icon: 'lucide:calculator',
    title: 'Calcul mental',
    text: 'Choisis les opérations et les nombres, puis lance le chrono si tu veux gagner en vitesse.'
  },
  {
    icon: 'lucide:zap',
    title: 'Automatismes',
    text: 'De la sixième à la terminale, travaille tes réflexes avec des exercices générés sur ton appareil.'
  }
]
</script>

<template>
  <section
    id="fonctionnalites"
    aria-label="Fonctionnalités"
  >
    <div class="wrap">
      <div
        v-for="feature of features"
        :key="feature.title"
      >
        <span class="stamp">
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
  grid-template-columns: repeat(4, 1fr);
  gap: 2.5rem;

  > :nth-child(2) .stamp {
    background-color: var(--sun);
    transform: rotate(6deg);
  }

  > :nth-child(3) .stamp {
    background-color: #ff8977;
  }

  > :nth-child(4) .stamp {
    background-color: #92d3fc;
    transform: rotate(6deg);
  }
}

.stamp {
  display: inline-grid;
  place-items: center;
  width: 3.55rem;
  aspect-ratio: 1;
  background-color: var(--aqua);
  border: var(--line);
  border-radius: 0.95rem;
  box-shadow: 2px 3px var(--ink);
  transform: rotate(-6deg);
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
