<script setup lang="ts">
import { anchors, site } from '~/site/meta'

const year = new Date().getFullYear()

const links = [
  { href: site.lessons, icon: 'lucide:book-open', label: 'Mes cours de maths' },
  { href: site.github, icon: 'bi:github', label: 'Code source sur GitHub' },
  { href: site.contact, icon: 'lucide:mail', label: 'Me contacter' }
]
</script>

<template>
  <footer class="paper">
    <div class="wrap">
      <div class="upper">
        <div class="sign">
          <NuxtLink
            class="logo"
            to="/"
          >
            <img
              src="/images/icone.png"
              width="56"
              height="56"
              alt=""
            >
            {{ site.name }}
          </NuxtLink>
          <p>
            Application créée par <a :href="site.contact">{{ site.author }}</a>,
            <br>
            professeur de mathématiques dans le secondaire.
          </p>
        </div>
        <div class="pages">
          <a
            v-for="link of links"
            :key="link.href"
            :href="link.href"
          >
            <Icon
              :name="link.icon"
              size="21"
            />
            {{ link.label }}
            <Icon
              name="lucide:arrow-up-right"
              size="17"
            />
          </a>
        </div>
        <a
          class="round up"
          :href="`#${anchors.top}`"
          aria-label="Haut de page"
        >
          <Icon
            name="lucide:arrow-up"
            size="25"
          />
        </a>
      </div>
      <div class="bottom">
        <span>Copyright &copy; 2025 - {{ year }}, tous droits réservés.</span>
        <NuxtLink to="/confidentialite/">Politique de confidentialité</NuxtLink>
        <NuxtLink to="/conditions/">Conditions d’utilisation</NuxtLink>
      </div>
    </div>
  </footer>
</template>

<style scoped lang="scss">
footer {
  border-top: var(--line);

  a {
    text-decoration: none;
    line-height: 1.3;

    &:hover {
      text-decoration: underline;
    }
  }
}

.upper {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: var(--gap-xl);
  padding-block: clamp(2.2rem, 4vw, 2.9rem);
}

.logo {
  display: inline-flex;
  align-items: center;
  gap: var(--gap-m);
  font-weight: var(--heavy);
  font-size: clamp(1.35rem, 2.1vw, 1.85rem);
  letter-spacing: -0.045em;

  img {
    transform: rotate(-7deg);
    border-radius: var(--radius-s);
  }
}

.sign p {
  margin-top: var(--gap-s);

  a {
    text-decoration: underline 3px var(--aqua-dark);
  }
}

.pages {
  display: grid;
  gap: var(--gap-m);

  a {
    display: flex;
    gap: var(--gap-s);
    align-items: center;
    font-weight: var(--heavy);
    white-space: nowrap;
  }
}

.up {
  background: var(--aqua);
}

.bottom {
  border-top: var(--line-thin);
  display: flex;
  align-items: center;
  gap: 2.5rem;
  padding-block: var(--gap-l);
  font-size: var(--font-s);

  span {
    margin-right: auto;
  }
}

@media (width <= $medium) {
  .upper {
    gap: var(--gap-m);
  }

  .bottom {
    gap: var(--gap-l);
  }
}

@media (width <= $small) {
  .upper {
    display: grid;
    grid-template-columns: 1fr auto;
    align-items: start;
    gap: var(--gap-l) var(--gap-s);
  }

  .sign {
    grid-column: 1 / -1;
    grid-row: 1;

    p {
      font-size: var(--font-s);
    }
  }

  .logo {
    max-width: calc(100% - 3.5rem);
    font-size: clamp(1.14rem, 5.6vw, 1.55rem);
    gap: var(--gap-xs);

    img {
      width: 2em;
    }
  }

  .pages {
    grid-row: 2;
    grid-column: 1 / -1;
    font-size: var(--font-s);
    gap: var(--gap-s);
  }

  .up {
    grid-column: 2;
    grid-row: 1;
  }

  .bottom {
    display: grid;
    gap: var(--gap-s);
    font-size: var(--font-xs);

    span {
      order: 1;
      margin-top: var(--gap-2xs);
    }
  }
}
</style>
