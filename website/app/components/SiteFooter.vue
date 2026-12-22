<script setup lang="ts">
import { anchors, site } from '~/site/meta'

const year = computed(() => (new Date()).getFullYear())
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
          <a :href="site.lessons">
            <Icon
              name="lucide:book-open"
              size="21"
            />
            Mes cours de maths
            <Icon
              name="lucide:arrow-up-right"
              size="17"
            />
          </a>
          <a :href="site.github">
            <Icon
              name="bi:github"
              size="21"
            />
            Code source sur GitHub
            <Icon
              name="lucide:arrow-up-right"
              size="17"
            />
          </a>
          <a :href="site.contact">
            <Icon
              name="lucide:mail"
              size="21"
            />
            Me contacter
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
        <span>Copyright &copy; {{ year }}, tous droits réservés.</span>
        <NuxtLink to="/confidentialite/">Politique de confidentialité</NuxtLink>
        <NuxtLink to="/conditions/">Conditions d’utilisation</NuxtLink>
      </div>
    </div>
  </footer>
</template>

<style scoped lang="scss">
footer {
  border-top: var(--line);
  font-size: 1.08rem;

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
  gap: 2rem;
  padding-block: clamp(2.2rem, 4vw, 2.9rem);
}

.logo {
  display: inline-flex;
  align-items: center;
  gap: 1rem;
  font-weight: var(--heavy);
  font-size: clamp(1.35rem, 2.1vw, 1.85rem);
  letter-spacing: -0.045em;

  img {
    transform: rotate(-7deg);
    border-radius: 0.5rem;
  }
}

.sign p {
  margin-top: 0.75rem;

  a {
    text-decoration: underline 3px var(--aqua-dark);
  }
}

.pages {
  display: grid;
  gap: 1.1rem;

  a {
    display: flex;
    gap: 0.67rem;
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
  padding-block: 1.45rem;
  font-size: 0.965rem;

  span {
    margin-right: auto;
  }
}

@media (width <= $medium) {
  .upper {
    gap: 1rem;
  }

  .bottom {
    gap: 1.4rem;
  }
}

@media (width <= $small) {
  .upper {
    display: grid;
    grid-template-columns: 1fr auto;
    align-items: start;
    gap: 1.75rem 0.8rem;
  }

  .sign {
    grid-column: 1 / -1;
    grid-row: 1;

    p {
      font-size: 1rem;
    }
  }

  .logo {
    max-width: calc(100% - 3.5rem);
    font-size: clamp(1.14rem, 5.6vw, 1.55rem);
    gap: 0.6rem;

    img {
      width: 2em;
    }
  }

  .pages {
    grid-row: 2;
    grid-column: 1 / -1;
    font-size: 0.98rem;
    gap: 0.82rem;
  }

  .up {
    grid-column: 2;
    grid-row: 1;
  }

  .bottom {
    display: grid;
    gap: 0.82rem;
    font-size: 0.9rem;

    span {
      order: 1;
      margin-top: 0.25rem;
    }
  }
}
</style>
