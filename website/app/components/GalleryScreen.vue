<script setup lang="ts">
import { type GalleryItem, screenSize } from '~/site/screens'

type Note = GalleryItem['notes'][number]

defineProps<{ screen: GalleryItem }>()
defineEmits<{ zoom: [] }>()

/**
 * Draws a curved arrow from a note heading to its target in the 290 × 595 SVG viewBox.
 * @param note Target coordinates expressed as percentages of the screenshot frame.
 * @param index Zero-based note position determining which heading the arrow starts from.
 * @returns SVG path data for the curve and arrowhead.
 */
function arrow(note: Note, index: number) {
  const x = Math.round(290 * note.x / 100)
  const y = Math.round(595 * note.y / 100)
  const start = index === 0 ? 108 : 382
  const bend = Math.round((start + y * 2) / 3) + 10
  return `M420 ${start} C410 ${bend} ${x + 80} ${y + 6} ${x} ${y} m18 -17 -18 17 21 14`
}

/**
 * Tells whether a note points above its heading, where a plain curve would cross the
 * heading. Its arrow then curls back instead.
 * @param note The target of the arrow.
 * @param index Zero-based note position.
 */
function curls(note: Note, index: number) {
  return note.y < (index === 0 ? 15 : 60)
}
</script>

<template>
  <div class="preview">
    <div class="phone">
      <a
        class="screen"
        :href="screen.image"
        aria-haspopup="dialog"
        :aria-label="`Agrandir la capture «&#8239;${screen.title}&#8239;»`"
        @click.prevent="$emit('zoom')"
      >
        <img
          :src="screen.image"
          :alt="screen.alt"
          loading="lazy"
          v-bind="screenSize"
        >
        <span class="round">
          <Icon
            name="lucide:zoom-in"
            size="21"
          />
        </span>
      </a>
      <div
        class="pointers"
        aria-hidden="true"
      >
        <div
          v-for="(note, index) in screen.notes"
          :key="note.title"
          class="pointer"
          :style="{ '--x': note.x + '%', '--y': note.y + '%' }"
        >
          <svg
            v-if="curls(note, index)"
            class="curl"
            viewBox="0 0 208 100"
          >
            <path
              d="M204 95C150 87 160 27 122 24C101 23 89 46 107 48C136 52 140 9 78 28Q32 42 4 27M15 46 4 27 26 22"
            />
          </svg>
          <svg
            v-else
            class="curve"
            viewBox="0 0 290 595"
            preserveAspectRatio="none"
          >
            <path :d="arrow(note, index)" />
          </svg>
          <svg
            class="short"
            viewBox="0 0 74 40"
          >
            <path
              v-if="curls(note, index)"
              d="M71 24Q39 47 3 35M14 47 3 35 19 29"
            />
            <path
              v-else
              d="M69 15Q52 42 3 29M17 19 3 29 13 39"
            />
          </svg>
          <b class="flag">{{ index + 1 }}</b>
        </div>
      </div>
    </div>
    <div
      class="notes"
      aria-live="polite"
      aria-atomic="true"
    >
      <div
        v-for="(note, index) in screen.notes"
        :key="note.title"
      >
        <b
          class="flag"
          aria-hidden="true"
        >{{ index + 1 }}</b>
        <h3>{{ note.title }}</h3>
        <p>{{ note.text }}</p>
      </div>
    </div>
  </div>
</template>

<style scoped lang="scss">
.preview {
  display: grid;
  align-items: center;
  grid-template-columns: 40.3% 39%;
  justify-content: space-between;
}

.phone {
  position: relative;

  &::before,
  &::after {
    content: '';
    position: absolute;
    pointer-events: none;
  }

  &::before {
    width: 149%;
    aspect-ratio: 1;
    top: 50%;
    left: 50%;
    transform: translate(-50%, -50%) rotate(16deg);
    border-radius: 50%;
    background:
      linear-gradient(4deg, transparent 12%, var(--aqua) 55%, transparent 118%),
      radial-gradient(circle, var(--aqua-dark) 2px, transparent 2.45px) 0 0 / 11px 11px var(--aqua);
  }

  &::after {
    inset: 0 -32%;
    background: url('/images/etoiles.svg') center / contain no-repeat;
  }
}

.screen {
  display: block;
  position: relative;
  transform: rotate(-3.2deg);
  cursor: zoom-in;
  z-index: 1;

  img {
    width: 100%;
    border: 3px solid var(--ink);
    box-shadow: var(--shadow-l);
    border-radius: 11% / 5.3%;
  }

  .round {
    position: absolute;
    bottom: 5.5%;
    left: -1.38rem;
    transform: rotate(3deg);
    border-width: 2px;
  }

  &:hover .round {
    background: var(--sun);
  }
}

.pointer,
.notes > div {
  --marker: var(--sun);

  &:last-child {
    --marker: var(--salmon);
  }
}

.pointer {
  position: absolute;
  inset: 0;
  z-index: 2;
  pointer-events: none;

  svg {
    display: block;
    width: 100%;
    fill: none;
    stroke: currentcolor;
    stroke-width: 3.3;
    stroke-linecap: round;
    stroke-linejoin: round;
    overflow: visible;
  }

  .curl {
    position: absolute;
    top: var(--y);
    left: var(--x);
    width: calc(146% - var(--x));
    transform: translateY(-27%);
  }

  .short {
    display: none;
  }

  .curve {
    height: 100%;
  }
}

.notes {
  align-self: stretch;
  display: grid;
  grid-template-rows: 46% 40%;
  align-content: end;

  h3 {
    position: relative;
    display: inline-block;
    font-family: Caveat, cursive;
    font-size: clamp(1.7rem, 2.88vw, 2.45rem);
    font-weight: 700;
    line-height: 1.07;
    letter-spacing: -0.03em;
    transform: rotate(-4deg);

    &::before {
      content: '';
      position: absolute;
      inset: auto -3% 1px;
      height: 0.33em;
      background: var(--marker);
      z-index: -1;
      clip-path: polygon(2% 14%, 98% 0, 100% 80%, 0 100%);
      transform: rotate(1deg);
    }
  }

  div:last-child h3 {
    transform: rotate(-2deg);
  }

  p {
    max-width: 16.5rem;
    font-size: clamp(1rem, 1.42vw, 1.16rem);
    line-height: 1.45;
    margin-top: var(--gap-m);
    text-wrap: pretty;
  }
}

.flag {
  display: none;
}

@media (width <= $medium) {
  .preview {
    width: 93%;
    margin-left: auto;
  }
}

@media (width <= $mobile) {
  .preview {
    display: block;
    width: 100%;
  }

  .phone {
    width: 57%;
    margin-inline: auto;

    &::before {
      width: 154%;
      top: 42%;
    }
  }

  .flag {
    display: inline-grid;
    place-items: center;
    vertical-align: top;
    margin: 0.15rem 0.8rem 0 0;
    width: 1.55rem;
    aspect-ratio: 1;
    box-shadow: var(--shadow-s);
    border: var(--line-thin);
    border-radius: 50%;
    background: var(--marker);
    font-weight: var(--heavy);
    font-size: var(--font-s);
    line-height: 1;
  }

  .pointer {
    inset: var(--y) -13% auto var(--x);

    .curl,
    .curve {
      display: none;
    }

    .short {
      display: block;
      transform: translateY(-72.5%);

      path {
        vector-effect: non-scaling-stroke;
        stroke-width: 2.25;
      }
    }

    &:has(.curl) .short {
      transform: translateY(-87.5%);
    }

    .flag {
      margin: 0;
      position: absolute;
      left: 100%;
      top: -35%;
      transform: translateY(-50%);
    }

    &:has(.curl) .flag {
      top: -28%;
    }
  }

  .notes {
    grid-template-rows: auto;
    margin-top: var(--gap-xl);
    gap: var(--gap-l);

    h3 {
      font-size: min(1.9rem, 9vw);
      transform: rotate(-2deg);
    }

    p {
      max-width: none;
      font-size: var(--font-s);
      margin-top: var(--gap-xs);
    }
  }
}
</style>
