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
          Des quiz corrigés, du calcul mental et des automatismes pour t’entraîner de la
          <strong>6<sup>e</sup> à la 1<sup>re</sup>&nbsp;STMG</strong>, même hors ligne.
        </p>
        <div class="links">
          <a
            href="#quiz"
            class="action primary"
          >
            <Icon
              name="bi:play-fill"
              size="26"
            />
            Essayer le quiz
          </a>
          <a
            href="#captures"
            class="action"
          >
            <Icon
              name="lucide:smartphone"
              size="21"
            />
            Voir l’appli
          </a>
        </div>
      </div>
      <div class="art">
        <div class="phone">
          <img
            src="/images/chapitres.webp"
            alt="Accueil de Révise tes maths en cinquième avec les chapitres et les scores."
            width="1170"
            height="2412"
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
  padding-block: clamp(2.5rem, 4vw, 4rem);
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
  margin-bottom: 1.15rem;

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
  text-wrap: balance;
  font-size: clamp(1.13rem, 1.65vw, 1.38rem);
  line-height: 1.48;
}

strong {
  font-weight: 950;
}

sup {
  font-size: 0.6em;
}

.links {
  margin-top: 2rem;
  display: flex;
  flex-wrap: wrap;
  gap: 1.2rem;
}

.art {
  position: relative;
  width: 105%;
  aspect-ratio: 600 / 610;
  background: url('/images/geometrie.svg') center / contain no-repeat;
  display: grid;
  place-items: center;
}

.phone {
  width: 45.5%;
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
    border-radius: 10% / 4.85%;
  }
}

@media (width <= 62rem) {
  .links {
    gap: 1rem;
    margin-top: 1.45rem;
  }

  .action {
    font-size: 0.98rem;
    padding-inline: 0.9rem;
  }

  .art {
    width: 108%;
  }
}

@media (width <= 50rem) {
  .wrap {
    grid-template-columns: minmax(0, 1fr);
    justify-items: center;
    text-align: center;
    padding-block: 4rem 1.5rem;
    gap: 2rem;
  }

  h1 {
    margin: 0 auto 1.25rem;
    font-size: min(15vw, 6rem);
  }

  p {
    max-width: 28rem;
    text-wrap: balance;
  }

  .links {
    justify-content: center;
  }

  .art {
    width: min(110%, 31rem);
  }
}

@media (width <= 26rem) {
  .action {
    gap: 0.3rem;
    padding: 0.5rem 0.6rem;
    min-height: 3rem;
    font-size: 0.95rem;
  }

  .links {
    gap: 0.8rem;
  }
}

@media (width <= 23.5rem) {
  .action:not(.primary) .vue-icon {
    display: none;
  }
}

@media (width <= 22rem) {
  .links {
    flex-direction: column;
  }

  .action:not(.primary) .vue-icon {
    display: inline-block;
  }
}
</style>
