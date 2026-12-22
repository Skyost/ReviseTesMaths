<script setup lang="ts">
import { anchors } from '~/site/meta'
import { screenSize, screens } from '~/site/screens'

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
    :id="anchors.gallery"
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
        <GallerySwitcher
          class="switcher"
          :title="screen.title"
          :position="current + 1"
          :total="screens.length"
          @change="change"
        />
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
          v-bind="screenSize"
        >
        <GallerySwitcher
          :title="screen.title"
          :position="current + 1"
          :total="screens.length"
          @change="change"
        />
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
  padding-block: var(--space);
}

h2 {
  font-size: clamp(1.95rem, 3.24vw, 2.64rem);
  line-height: 1.04;
}

.pick p {
  margin-top: var(--gap-2xs);
}

.choices {
  display: grid;
  gap: var(--gap-xs);
  margin-top: var(--gap-xl);
  max-width: 19rem;

  button {
    display: flex;
    align-items: center;
    gap: var(--gap-m);
    padding: var(--gap-s) var(--gap-m);
    font-weight: var(--bold);
    text-align: left;
    line-height: 1.4;
    border: 2px solid transparent;
    border-radius: var(--radius);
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
    box-shadow: var(--shadow);
  }
}

.arrows.switcher {
  display: none;
}

@media (width <= $large) {
  .choices {
    margin-top: var(--gap-m);
    gap: var(--gap-2xs);
    width: 78%;

    button {
      padding-inline: var(--gap-s);
      gap: var(--gap-xs);
      font-size: var(--font-s);
    }
  }
}

@media (width <= $medium) {
  .wrap {
    display: block;
    max-width: 44rem;
  }

  h2 {
    font-size: clamp(2rem, 7vw, 2.6rem);
  }

  .pick p,
  .choices {
    display: none;
  }

  .arrows.switcher {
    display: flex;
    margin-block: var(--gap-m) var(--gap-l);
    gap: var(--gap-xs);

    :deep(p) {
      font-weight: var(--heavy);
      display: flex;
      align-items: center;
      gap: var(--gap-s);
      font-size: var(--font-s);
    }

    :deep(small) {
      font-weight: var(--bold);
      font-size: var(--font-xs);
      color: var(--muted);
      white-space: nowrap;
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
    border-radius: var(--radius-l);
  }

  .arrows {
    margin-top: var(--gap-m);
    background: var(--ink);
    padding: var(--gap-xs);
    border-radius: var(--radius-l);
  }

  :deep(p) {
    color: white;
    font-weight: var(--bold);
    line-height: 1.3;
  }

  :deep(small) {
    display: block;
    font-weight: 600;
  }
}

.close {
  position: fixed;
  top: 1rem;
  right: 1rem;
}

@media (width <= $mobile) {
  .viewer img {
    max-height: calc(100dvh - 12rem);
  }

  .close {
    position: static;
    display: flex;
    margin: 0 0 var(--gap-s) auto;
  }
}
</style>
