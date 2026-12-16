<script setup lang="ts">
import { screens } from '~/site/screens'

const viewer = useTemplateRef('viewer')
/** The preview and the dialog share one index, initially set to the chapter list. */
const current = ref(1)
const screen = computed(() => screens[current.value]!)

/**
 * Moves one screen at a time, wrapping at either end of the gallery.
 * @param direction Use `-1` for the previous screen or `1` for the next one.
 */
function change(direction: number) {
  current.value = (current.value + direction + screens.length) % screens.length
}

let start: Touch | undefined

/** Records the swipe origin for a single finger and clears it when another finger touches the screen. */
function onTouchStart(event: TouchEvent) {
  start = event.touches.length === 1 ? event.touches[0] : undefined
}

/**
 * Changes screens when horizontal movement exceeds both 50 CSS pixels and vertical
 * movement, so scrolling the page or tapping the zoom link keeps the current screen.
 */
function onTouchEnd(event: TouchEvent) {
  const end = event.changedTouches[0]
  if (!start || !end) return

  const dx = end.clientX - start.clientX
  const dy = end.clientY - start.clientY
  if (Math.abs(dx) > Math.max(50, Math.abs(dy))) change(dx < 0 ? 1 : -1)
  start = undefined
}
</script>

<template>
  <section
    id="captures"
    class="paper"
    aria-labelledby="galerie"
  >
    <div class="wrap">
      <div class="pick">
        <h2 id="galerie">
          L’appli en images
        </h2>
        <p>Choisis un écran pour l’explorer.</p>
        <div
          class="choices"
          role="group"
          aria-label="Écrans de l’application"
        >
          <button
            v-for="(item, index) in screens"
            :key="item.image"
            :aria-pressed="current === index"
            @click="current = index"
          >
            <Icon
              :name="item.icon"
              size="24"
            />
            {{ item.title }}
            <Icon
              name="lucide:chevron-right"
              size="21"
            />
          </button>
        </div>
        <div class="arrows switcher">
          <button
            class="round"
            aria-label="Capture précédente"
            @click="change(-1)"
          >
            <Icon
              name="lucide:arrow-left"
              size="22"
            />
          </button>
          <b aria-live="polite">
            {{ screen.title }}
            <small>{{ current + 1 }} / {{ screens.length }}</small>
          </b>
          <button
            class="round"
            aria-label="Capture suivante"
            @click="change(1)"
          >
            <Icon
              name="lucide:arrow-right"
              size="22"
            />
          </button>
        </div>
      </div>
      <GalleryScreen
        :screen="screen"
        @zoom="viewer?.showModal()"
        @touchstart.passive="onTouchStart"
        @touchend.passive="onTouchEnd"
      />
    </div>
    <dialog
      ref="viewer"
      aria-label="Captures d’écran"
      @click.self="viewer?.close()"
      @keydown.left.prevent="change(-1)"
      @keydown.right.prevent="change(1)"
    >
      <div
        class="viewer"
        @touchstart.passive="onTouchStart"
        @touchend.passive="onTouchEnd"
      >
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
          :src="screen.image"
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
  overflow: clip;
}

.wrap {
  display: grid;
  grid-template-columns: 37% 63%;
  align-items: center;
  padding-block: 4.7rem 5.2rem;
}

h2 {
  font-size: clamp(1.95rem, 3.24vw, 2.64rem);
  line-height: 1.04;
}

.pick p {
  font-size: 1.17rem;
  margin-top: 0.35rem;
}

.choices {
  display: grid;
  gap: 0.45rem;
  margin-top: 1.9rem;
  max-width: 19rem;

  button {
    display: flex;
    align-items: center;
    gap: 1rem;
    padding: 0.76rem 1rem;
    font-weight: 850;
    font-size: 1.16rem;
    text-align: left;
    line-height: 1.4;
    border: 2px solid transparent;
    border-radius: 0.8rem;
  }

  .vue-icon:last-child {
    margin-left: auto;
    visibility: hidden;
  }

  button:hover,
  [aria-pressed='true'] {
    background: white;
    border-color: var(--ink);

    .vue-icon:last-child {
      visibility: visible;
    }
  }

  button[aria-pressed='true'] {
    background: var(--sun);
    box-shadow: 4px 4px var(--ink);
  }
}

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

.switcher {
  display: none;
}

@media (width <= 69rem) {
  .wrap {
    padding-block: 3.2rem;
  }

  .pick p {
    font-size: 1.05rem;
  }

  .choices {
    margin-top: 1rem;
    gap: 0.15rem;
    width: 78%;

    button {
      padding-inline: 0.65rem;
      gap: 0.6rem;
      font-size: 1rem;
    }
  }
}

@media (width <= 58rem) {
  .wrap {
    display: block;
    max-width: 44rem;
    padding-block: 2.8rem;
  }

  h2 {
    font-size: clamp(2rem, 7vw, 2.6rem);
  }

  .pick p,
  .choices {
    display: none;
  }

  .switcher {
    display: flex;
    margin-block: 1.2rem 1.65rem;
    gap: 0.4rem;

    b {
      font-weight: 950;
      display: flex;
      align-items: center;
      gap: 0.7rem;
      font-size: clamp(0.9rem, 4.7vw, 1rem);
    }

    small {
      font-weight: 800;
      font-size: 0.88rem;
      color: #484850;
      white-space: nowrap;
    }

    button {
      width: 2.6rem;
      height: 2.6rem;
    }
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

@media (width <= 38rem) {
  .wrap {
    padding-block: 2.5rem 2.85rem;
  }
}

@media (width <= 34rem) {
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
