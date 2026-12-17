<script setup lang="ts">
import { faq } from '~/site/faq'
import { site } from '~/site/meta'

const { bank } = useAppConfig()
usePageHead()
</script>

<template>
  <div>
    <HomeHero />
    <AppFeatures />
    <AppGallery />
    <MiniQuiz />
    <section
      id="faq"
      class="faq wrap"
      aria-labelledby="questions"
    >
      <h2 id="questions">
        Questions fréquentes
      </h2>
      <div>
        <details
          v-for="entry of faq(bank.grades)"
          :key="entry.question"
        >
          <summary>{{ entry.question }}</summary>
          <p>
            <template
              v-for="(part, index) of entry.answer"
              :key="index"
            >
              <span
                v-if="typeof part === 'string'"
                v-text="part"
              />
              <a
                v-else
                :href="part.href"
                v-text="part.text"
              />
            </template>
          </p>
        </details>
      </div>
    </section>
    <section
      id="telechargement"
      class="download"
      aria-labelledby="sortie"
    >
      <div class="wrap">
        <h2 id="sortie">
          Bientôt disponible&#8239;!
        </h2>
        <p>En attendant la sortie sur les stores, tu peux suivre les versions de l’appli sur GitHub ou explorer son code.</p>
        <div class="links">
          <a
            :href="`${site.github}/releases`"
            class="action"
          >
            <Icon
              name="bi:github"
              size="21"
            />
            Versions GitHub
          </a>
          <a
            :href="site.github"
            class="code"
          >
            <Icon
              name="lucide:code-xml"
              size="22"
            />
            Code source
          </a>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped lang="scss">
.faq {
  padding-block: var(--space);
  display: grid;
  grid-template-columns: 2fr 3fr;
  gap: 2rem;

  details {
    border-bottom: 2px solid var(--ink);
  }

  details:first-child {
    border-top: 2px solid var(--ink);
  }

  summary {
    cursor: pointer;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 1.5rem;
    padding-block: 1.1rem;
    font-weight: 900;
    font-size: 1.2rem;
    line-height: 1.3;
    list-style: none;

    &::-webkit-details-marker {
      display: none;
    }

    &::after {
      content: '+';
      font-size: 1.7rem;
      font-weight: 900;
      line-height: 1;
    }

    &:hover {
      color: var(--teal);
    }
  }

  details[open] summary::after {
    content: '−';
  }

  p {
    padding-bottom: 1.4rem;
  }
}

.download {
  padding-block: 3.85rem 4.15rem;
  background: var(--sun);
  border-top: var(--line);
  text-align: center;

  h2 {
    font-size: clamp(2rem, 4vw, 3.55rem);
  }

  p {
    margin: 1rem auto 1.65rem;
    max-width: 31rem;
    font-size: 1.13rem;
    line-height: 1.45;
    text-wrap: balance;
  }
}

.links {
  justify-content: center;
  gap: 1.8rem;
}

.code {
  display: flex;
  align-items: center;
  gap: 0.55rem;
}

@media (width <= 50rem) {
  .faq {
    grid-template-columns: 1fr;
  }

  .download {
    padding-block: 3.1rem 3.3rem;

    p {
      font-size: 1.04rem;
    }
  }

  .links {
    gap: 1.45rem;
  }
}
</style>
