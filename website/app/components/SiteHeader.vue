<script setup lang="ts">
import { anchors, menu as sections, site } from '~/site/meta'

const menu = ref(false)
const toggle = useTemplateRef('toggle')
const header = useTemplateRef('header')

/** Closes the mobile menu when the user presses outside the header or moves focus away from it. */
function closeOutside(event: Event) {
  if (menu.value && event.target instanceof Node && !header.value?.contains(event.target)) menu.value = false
}

// A tap outside the menu does not always move keyboard focus.
watch(menu, (expanded, _, onCleanup) => {
  if (!expanded) return
  document.addEventListener('pointerdown', closeOutside)
  document.addEventListener('focusin', closeOutside)
  onCleanup(() => {
    document.removeEventListener('pointerdown', closeOutside)
    document.removeEventListener('focusin', closeOutside)
  })
})

/** Handles Escape by closing the menu and returning keyboard focus to its toggle. */
function dismiss() {
  if (menu.value) {
    menu.value = false
    toggle.value?.focus()
  }
}
</script>

<template>
  <header
    :id="anchors.top"
    ref="header"
    @keydown.esc="dismiss"
  >
    <div class="wrap bar">
      <a
        href="/"
        class="brand"
      >
        <img
          src="/images/icone.png"
          width="46"
          height="46"
          alt=""
        >
        {{ site.name }}
      </a>
      <button
        ref="toggle"
        type="button"
        class="toggle"
        aria-controls="navigation"
        :aria-expanded="menu"
        :aria-label="menu ? 'Fermer le menu' : 'Ouvrir le menu'"
        @click="menu = !menu"
      >
        <Icon
          :name="menu ? 'lucide:x' : 'lucide:menu'"
          size="28"
        />
      </button>
      <nav
        id="navigation"
        :class="{ open: menu }"
        aria-label="Navigation principale"
        @click="menu = false"
      >
        <a
          v-for="section of sections"
          :key="section.anchor"
          :href="`/#${section.anchor}`"
        >{{ section.label }}</a>
        <a
          class="action primary download"
          :href="`/#${anchors.download}`"
        >
          <Icon
            name="lucide:download"
            size="20"
          />
          Téléchargement
        </a>
      </nav>
    </div>
  </header>
</template>

<style scoped lang="scss">
header {
  --bar: 5.3rem;

  background-color: var(--paper);
  border-bottom: var(--line);
  position: relative;
  z-index: 2;
}

.bar,
.brand,
nav {
  display: flex;
  align-items: center;
}

.bar {
  justify-content: space-between;
  min-height: var(--bar);
  gap: var(--gap-m);
}

a {
  text-decoration: none;
  white-space: nowrap;
}

.brand {
  gap: var(--gap-s);
  font-size: var(--font-xl);
  font-weight: var(--heavy);
  letter-spacing: -0.045em;
  line-height: 1;

  img {
    border-radius: var(--radius-s);
    transform: rotate(-6deg);
  }
}

nav {
  gap: clamp(1.1rem, 2.5vw, 2.5rem);
  font-size: var(--font-s);

  a:not(.download):hover {
    text-decoration: underline wavy var(--coral) 2px;
    text-underline-offset: 0.35em;
  }
}

.download {
  --lift: 3px;

  margin-left: clamp(0rem, 3vw, 3rem);
  min-height: var(--tap);
  padding: var(--gap-xs) var(--gap-m);
  border-radius: var(--radius-s);
}

.toggle {
  display: none;
}

@media (width <= $large) {
  .brand {
    font-size: var(--font-l);
  }

  nav {
    gap: var(--gap-m);
  }

  .download {
    margin-left: 0;
  }
}

@media (width <= $medium) {
  header {
    --bar: 4.65rem;
  }

  .toggle {
    display: grid;
    place-items: center;
    width: var(--tap);
    height: var(--tap);
    order: 1;
  }

  .download {
    margin: var(--gap-xs) 0 var(--gap-m);
    justify-self: start;
  }

  nav {
    display: none;

    &.open {
      display: grid;
      position: absolute;
      inset: 100% 0 auto;
      max-height: calc(100dvh - var(--bar));
      overflow-y: auto;
      background: var(--paper);
      border-block: var(--line);
      padding: var(--gap-s) var(--gutter);
      gap: 0;

      a {
        padding-block: var(--gap-s);
      }
    }
  }
}

@media (width <= $mobile) {
  .brand img {
    width: 2.5rem;
  }
}
</style>
