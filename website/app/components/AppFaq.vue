<script setup lang="ts">
import { faq } from '~/site/faq'
import { anchors } from '~/site/meta'

const { bank } = useAppConfig()
</script>

<template>
  <section
    :id="anchors.faq"
    class="wrap"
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
</template>

<style scoped lang="scss">
section {
  padding-block: var(--space);
  display: grid;
  grid-template-columns: 2fr 3fr;
  gap: 2rem;
}

details {
  border-bottom: var(--line-thin);

  &:first-child {
    border-top: var(--line-thin);
  }
}

summary {
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1.5rem;
  padding-block: 1.1rem;
  font-weight: var(--heavy);
  font-size: var(--font-l);
  line-height: 1.3;
  list-style: none;

  &::-webkit-details-marker {
    display: none;
  }

  &::after {
    content: '+';
    font-size: 1.7rem;
    line-height: 1;
  }

  &:hover {
    color: var(--teal);
  }

  [open] > &::after {
    content: '−';
  }
}

p {
  padding-bottom: 1.4rem;
}

@media (width <= $small) {
  section {
    grid-template-columns: 1fr;
  }
}
</style>
