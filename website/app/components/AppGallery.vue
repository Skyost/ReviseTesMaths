<script setup lang="ts">
const screens = [
  { image: 'niveaux', title: 'Choisis ta classe', alt: 'Sélection de la classe avec 16 chapitres en sixième et 14 en cinquième.' },
  { image: 'chapitres', title: 'Trouve ton chapitre', alt: 'Liste des chapitres de cinquième avec une pastille verte à côté de Proportionnalité.' },
  { image: 'choix', title: 'Fais une série', alt: 'Question chronométrée sur la proportionnalité, avec une réponse cochée parmi trois propositions.' },
  { image: 'bilan', title: 'Découvre ton score', alt: 'Fin de la série avec quatre bonnes réponses sur cinq en 27 secondes.' },
  { image: 'correction', title: 'Comprends tes erreurs', alt: 'Correction détaillée d’un calcul de réduction de 20 % sur un article à 60 €.' },
  { image: 'mental', title: 'Calcul mental', alt: 'Choix des opérations, de la taille des nombres, des décimaux, des calculs enchaînés et du chronomètre.' }
]

const strip = useTemplateRef('strip')
const viewer = useTemplateRef('viewer')
const atStart = ref(true)
const atEnd = ref(false)
const current = ref(0)
const screen = computed(() => screens[current.value]!)

function updateArrows() {
  const list = strip.value!
  atStart.value = list.scrollLeft <= 1
  atEnd.value = list.scrollLeft + list.clientWidth >= list.scrollWidth - 1
}

function scroll(direction: number) {
  const list = strip.value!
  const [first, second] = list.querySelectorAll('li')
  list.scrollBy({ left: direction * (second!.offsetLeft - first!.offsetLeft) })
}

function open(index: number) {
  current.value = index
  viewer.value?.showModal()
}

function change(direction: number) {
  current.value = (current.value + direction + screens.length) % screens.length
}

onMounted(() => {
  updateArrows()
  window.addEventListener('resize', updateArrows)
})
onUnmounted(() => window.removeEventListener('resize', updateArrows))
</script>

<template>
  <section
    id="captures"
    class="wrap"
    aria-labelledby="galerie"
  >
    <div class="top">
      <h2 id="galerie">
        L’appli en images
      </h2>
      <div class="arrows">
        <button
          class="round"
          aria-label="Faire défiler les captures vers la gauche"
          :disabled="atStart"
          @click="scroll(-1)"
        >
          <Icon
            name="lucide:arrow-left"
            size="23"
          />
        </button>
        <button
          class="round"
          aria-label="Faire défiler les captures vers la droite"
          :disabled="atEnd"
          @click="scroll(1)"
        >
          <Icon
            name="lucide:arrow-right"
            size="23"
          />
        </button>
      </div>
    </div>
    <ul
      ref="strip"
      @scroll.passive="updateArrows"
    >
      <li
        v-for="(item, index) in screens"
        :key="item.image"
      >
        <a
          :href="`/images/${item.image}.webp`"
          aria-haspopup="dialog"
          :aria-label="`Agrandir la capture «&#8239;${item.title}&#8239;»`"
          @click.prevent="open(index)"
        >
          <img
            :src="`/images/${item.image}.webp`"
            :alt="item.alt"
            loading="lazy"
            width="1170"
            height="2412"
          >
          {{ item.title }}
          <Icon
            name="lucide:zoom-in"
            size="17"
          />
        </a>
      </li>
    </ul>
    <dialog
      ref="viewer"
      aria-label="Captures d’écran"
      @click.self="viewer?.close()"
      @keydown.left.prevent="change(-1)"
      @keydown.right.prevent="change(1)"
    >
      <div class="viewer">
        <button
          aria-label="Fermer la capture"
          class="round close"
          @click="viewer?.close()"
        >
          <Icon
            name="lucide:x"
            size="24"
          />
        </button>
        <img
          :src="`/images/${screen.image}.webp`"
          :alt="screen.alt"
          width="1170"
          height="2412"
        >
        <div class="arrows">
          <button
            aria-label="Capture précédente"
            class="round"
            @click="change(-1)"
          >
            <Icon
              name="lucide:arrow-left"
              size="22"
            />
          </button>
          <p aria-live="polite">
            {{ screen.title }}
            <small>{{ current + 1 }} / {{ screens.length }}</small>
          </p>
          <button
            aria-label="Capture suivante"
            class="round"
            @click="change(1)"
          >
            <Icon
              name="lucide:arrow-right"
              size="22"
            />
          </button>
        </div>
      </div>
    </dialog>
  </section>
</template>

<style scoped lang="scss">
section {
  padding-block: var(--space);
}

.top,
.arrows {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
}

.round {
  flex-shrink: 0;
  background: var(--sun);
}

ul {
  --gap: clamp(1.25rem, 3vw, 2.4rem);
  --count: 4;

  display: grid;
  grid-auto-flow: column;
  grid-auto-columns: calc((100% + var(--gap)) / var(--count) - var(--gap));
  list-style: none;
  gap: var(--gap);
  position: relative;
  padding: 1rem 0.65rem;
  margin: 2rem -0.65rem -1rem;
  overflow-x: auto;
  scroll-snap-type: x mandatory;
  scroll-padding-inline: 0.65rem;
  scrollbar-width: none;
  scroll-behavior: smooth;
}

li {
  scroll-snap-align: start;

  a {
    display: block;
    text-align: center;
    text-wrap: balance;
    font-weight: 900;
    text-decoration: none;
    font-size: 1.05rem;
    cursor: zoom-in;
  }

  img {
    width: 100%;
    border: var(--line);
    border-radius: 10% / 5%;
    box-shadow: 4px 5px var(--ink);
    margin-bottom: 1.5rem;
    transition: transform 160ms;
  }

  a:hover img {
    transform: translateY(-0.4rem);
  }

  .vue-icon {
    margin-left: 0.15rem;
    vertical-align: -0.15em;
  }
}

dialog {
  max-width: 100%;
  max-height: 100%;
  padding: 0;
  border: none;
  color: var(--ink);
  background: none;
  overflow: visible;

  &::backdrop {
    background: rgb(17 19 24 / 88%);
  }
}

.viewer {
  width: min(94vw, 28rem);
  text-align: center;

  img {
    max-height: calc(100dvh - 8.5rem);
    width: auto;
    margin-inline: auto;
    border-radius: 1.3rem;
  }

  .arrows {
    margin-top: 1rem;
    background: var(--ink);
    padding: 0.55rem;
    border-radius: 1.25rem;
  }

  p {
    color: white;
    font-weight: 850;
    line-height: 1.3;
  }

  small {
    display: block;
    font-weight: 600;
  }
}

.close {
  position: fixed;
  top: 1rem;
  right: 1rem;
  background: white;
}

@media (width <= 62rem) {
  ul {
    --count: 3;
  }
}

@media (width <= 46rem) {
  ul {
    --count: 2;
  }
}

@media (width <= 34rem) {
  ul {
    --count: 1.2;
  }

  .top {
    align-items: flex-start;
  }

  .top .arrows {
    gap: 0.65rem;
  }

  .round {
    width: 2.75rem;
    height: 2.75rem;
  }

  .viewer img {
    max-height: calc(100dvh - 12rem);
  }

  .close {
    position: static;
    display: flex;
    margin: 0 0 0.85rem auto;
  }
}
</style>
