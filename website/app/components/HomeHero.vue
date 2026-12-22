<script setup lang="ts">
import { anchors } from '~/site/meta'
import { screenSize } from '~/site/screens'
</script>

<template>
  <section
    class="hero paper"
    aria-labelledby="titre"
  >
    <div class="wrap">
      <div class="intro">
        <h1 id="titre">
          Révise tes <span>maths&#8239;!</span>
        </h1>
        <p>
          Des quiz corrigés, du calcul mental et des automatismes pour t’entraîner du
          <strong>collège au lycée</strong>, même hors ligne.
        </p>
        <StoreLinks />
        <div class="links">
          <a :href="`#${anchors.quiz}`">
            <Icon
              name="bi:play-fill"
              size="22"
            />
            Essayer le quiz
          </a>
          <a :href="`#${anchors.gallery}`">
            <Icon
              name="lucide:smartphone"
              size="18"
            />
            Voir l’appli
          </a>
        </div>
      </div>
      <div class="art">
        <div class="phone">
          <img
            src="/images/screenshots/chapitres.webp"
            alt="Accueil de Révise tes maths en seconde avec les scores et la révision du jour."
            v-bind="screenSize"
            fetchpriority="high"
          >
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped lang="scss">
.hero {
  overflow: clip;
}

.wrap {
  display: grid;
  grid-template-columns: 1fr 1fr;
  align-items: center;
  padding-block: var(--space-s);
}

.intro {
  position: relative;
  z-index: 1;
}

h1 {
  width: fit-content;
  font-size: min(8.7vw, 7rem);
  line-height: 0.95;
  transform: rotate(-3deg);
  white-space: nowrap;
  margin-bottom: var(--gap-m);

  span {
    display: block;
    font-size: 1.35em;
    color: var(--coral);
    paint-order: stroke fill;
    -webkit-text-stroke: 0.065em var(--ink);
    text-shadow: 0.045em 0.055em var(--ink);
    letter-spacing: 0.018em;
  }
}

p {
  max-width: 31rem;
  margin-bottom: var(--gap-l);
  text-wrap: balance;
  font-size: clamp(1.13rem, 1.65vw, 1.38rem);
  line-height: 1.48;
}

strong {
  font-weight: var(--heavy);
}

.links {
  margin-top: var(--gap-m);
  gap: var(--gap-l);

  a {
    display: inline-flex;
    align-items: center;
    gap: var(--gap-xs);
    min-height: var(--tap);
  }
}

.art {
  position: relative;
  width: 105%;
  aspect-ratio: 600 / 610;
  background: url('/images/geometrie.svg') center / contain no-repeat;
  display: grid;
  place-items: center;
}

/* A phone drawn around the screenshot. */
.phone {
  width: 43%;
  position: relative;
  transform: rotate(8deg);
  border-radius: 15% / 7.5%;
  border: 2px solid #060605;
  background: #101013;
  box-shadow:
    inset 0 0 0 2px #74757b,
    inset 0 0 0 3px #35363c,
    4px 4px 0 #090a0d,
    10px 20px 24px -8px #39270c35;
  padding: 1.6%;

  &::before {
    content: '';
    position: absolute;
    top: 2.65%;
    width: 3.8%;
    aspect-ratio: 1;
    border-radius: 100%;
    background: #101013;
    left: 48.1%;
  }

  &::after {
    content: '';
    position: absolute;
    top: 20%;
    right: -2.2%;
    height: 12%;
    width: 1.4%;
    background: #242429;
    border-radius: 0 6px 6px 0;
    box-shadow: 0 5.4em #242429;
  }

  img {
    width: 100%;
    padding-top: 6%;
    background: var(--paper);
    border-radius: 10% / 4.85%;
  }
}

@media (width <= $medium) {
  .links {
    gap: var(--gap-m);
    margin-top: var(--gap-s);
    font-size: var(--font-s);
  }

  .art {
    width: 108%;
  }
}

@media (width <= $small) {
  .wrap {
    grid-template-columns: minmax(0, 1fr);
    justify-items: center;
    text-align: center;
    padding-block: 4rem var(--gap-l);
    gap: var(--gap-xl);
  }

  h1 {
    margin-inline: auto;
    font-size: min(15vw, 6rem);
  }

  p {
    max-width: 28rem;
  }

  .links {
    justify-content: center;
  }

  .art {
    width: min(110%, 31rem);
  }
}

@media (width <= $tiny) {
  .links {
    gap: var(--gap-s);
    font-size: var(--font-xs);
  }
}
</style>
