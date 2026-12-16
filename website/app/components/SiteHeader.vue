<script setup lang="ts">
import { site } from '~/site/meta'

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
    id="haut"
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
        <a href="/#fonctionnalites">Fonctionnalités</a>
        <a href="/#captures">Captures d’écran</a>
        <a href="/#quiz">Mini-quiz</a>
        <a href="/#faq">FAQ</a>
        <a
          class="action primary download"
          href="/#telechargement"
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
  min-height: 5.3rem;
  gap: 1rem;
}

a {
  text-decoration: none;
  white-space: nowrap;
}

.brand {
  gap: 0.8rem;
  font-size: 1.42rem;
  font-weight: 1000;
  letter-spacing: -0.045em;
  line-height: 1;

  img {
    border-radius: 0.65rem;
    transform: rotate(-6deg);
  }
}

nav {
  gap: clamp(1.1rem, 2.5vw, 2.5rem);
  font-size: 1.025rem;

  a:not(.download):hover {
    text-decoration: underline wavy var(--coral) 2px;
    text-underline-offset: 0.35em;
  }
}

.download {
  margin-left: clamp(0rem, 3vw, 3rem);
  min-height: 2.8rem;
  font-size: 1rem;
  padding: 0.62rem 1.05rem;
  border-radius: 0.7rem;
  box-shadow: 3px 3px 0 var(--ink);
}

.toggle {
  display: none;
}

@media (width <= 72rem) {
  .brand {
    font-size: 1.24rem;
  }

  nav {
    font-size: 0.96rem;
    gap: 1.1rem;
  }

  .download {
    margin-left: 0;
  }
}

@media (width <= 62rem) {
  .bar {
    min-height: 4.65rem;
  }

  .toggle {
    display: grid;
    place-items: center;
    width: 2.75rem;
    height: 2.75rem;
    order: 1;
  }

  .download {
    margin: 0.6rem 0 1rem;
    justify-self: start;
  }

  nav {
    display: none;

    &.open {
      display: grid;
      position: absolute;
      inset: 100% 0 auto;
      max-height: calc(100dvh - 4.65rem);
      overflow-y: auto;
      background: var(--paper);
      border-block: var(--line);
      padding: 0.75rem var(--gutter);
      gap: 0;

      a {
        padding-block: 0.8rem;
      }
    }
  }
}

@media (width <= 34rem) {
  .brand {
    font-size: 1.25rem;

    img {
      width: 2.5rem;
    }
  }
}
</style>
