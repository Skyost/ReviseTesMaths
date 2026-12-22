<script setup lang="ts">
import { anchors } from '~/site/meta'

const { quiz: questions } = useAppConfig()
const position = ref(0)
const score = ref(0)
const selected = ref<string>()
const prompt = useTemplateRef('prompt')
/** Advancing past the last question yields `undefined` and displays the score. */
const question = computed(() => questions[position.value])

/**
 * Scores only the first choice for the current question. Buttons marked `aria-disabled`
 * can still receive clicks while the explanation is visible.
 * @param choice The displayed text of the selected answer.
 */
function answer(choice: string) {
  if (selected.value !== undefined) return
  selected.value = choice
  if (choice === question.value?.answer) score.value++
}

/**
 * Advances through the questions to the score screen. From there, it restarts the quiz.
 * Waits for Vue to render the new heading before focusing it without scrolling.
 */
async function next() {
  if (question.value) {
    position.value++
  }
  else {
    position.value = 0
    score.value = 0
  }
  selected.value = undefined
  await nextTick()
  prompt.value?.focus({ preventScroll: true })
}
</script>

<template>
  <section
    :id="anchors.quiz"
    aria-labelledby="mini-quiz"
  >
    <div class="wrap">
      <div class="intro">
        <h2 id="mini-quiz">
          À toi de jouer&#8239;!
        </h2>
        <p>Trois questions tirées de l’appli. Choisis une réponse pour découvrir la correction.</p>
      </div>
      <div class="sheet">
        <template v-if="question">
          <div class="progress">
            Question {{ position + 1 }} sur {{ questions.length }}
            <div aria-hidden="true">
              <span
                v-for="i in questions.length"
                :key="i"
                :class="{ filled: i <= position + 1 }"
              />
            </div>
          </div>
          <h3
            ref="prompt"
            tabindex="-1"
          >
            {{ question.text }}
          </h3>
          <div class="choices">
            <button
              v-for="choice in question.choices"
              :key="choice"
              :aria-disabled="selected !== undefined"
              :class="{
                right: selected !== undefined && choice === question.answer,
                wrong: selected === choice && choice !== question.answer,
              }"
              @click="answer(choice)"
            >
              {{ choice }}
              <Icon
                v-if="selected !== undefined && choice === question.answer"
                name="lucide:check"
                size="20"
              />
              <Icon
                v-else-if="selected === choice"
                name="lucide:x"
                size="20"
              />
            </button>
          </div>
          <div role="status">
            <p v-if="selected !== undefined">
              <strong v-if="selected === question.answer">Bonne réponse&#8239;!</strong>
              <strong v-else>La bonne réponse était «&#8239;{{ question.answer }}&#8239;».</strong>
              {{ question.explanation }}
            </p>
          </div>
          <button
            v-if="selected !== undefined"
            class="action primary"
            @click="next"
          >
            {{ position + 1 === questions.length ? 'Voir mon score' : 'Question suivante' }}
            <Icon
              name="lucide:arrow-right"
              size="20"
            />
          </button>
        </template>
        <div
          v-else
          class="result"
        >
          <h3
            ref="prompt"
            tabindex="-1"
          >
            Ton score
            <span>{{ score }} / {{ questions.length }}</span>
          </h3>
          <p>{{ score === questions.length ? 'Un sans-faute, bravo\u202f!' : 'Tu peux refaire la série pour améliorer ton score.' }}</p>
          <button
            class="action primary"
            @click="next"
          >
            <Icon
              name="lucide:rotate-ccw"
              size="20"
            />
            Recommencer
          </button>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped lang="scss">
section {
  padding-block: var(--space);
  background: var(--aqua);
  border-block: var(--line);
}

.wrap {
  display: grid;
  grid-template-columns: 2fr 3fr;
  align-items: center;
  gap: 3rem;
}

.intro p {
  margin-top: var(--gap-s);
  max-width: 22rem;
  font-size: var(--font-l);
}

.sheet {
  padding: clamp(1.3rem, 3.5vw, 2.4rem);
  border: var(--line);
  box-shadow: var(--shadow-l);
  background-color: white;
  border-radius: var(--radius-l);

  .action {
    margin-top: var(--gap-l);
    min-height: 3rem;
    font-size: var(--font-s);
  }

  p {
    margin-top: var(--gap-l);
    font-size: var(--font-s);
  }
}

.progress,
.progress div {
  display: flex;
  align-items: center;
  gap: var(--gap-xs);
}

.progress {
  justify-content: space-between;
  margin-bottom: var(--gap-m);
  font-size: var(--font-s);
  font-weight: var(--bold);

  span {
    display: block;
    border-radius: 1rem;
    border: var(--line-thin);
    width: 1.8rem;
    height: 0.75rem;
  }

  .filled {
    background: var(--sun);
  }
}

.choices {
  margin-top: var(--gap-l);
  display: flex;
  flex-wrap: wrap;
  gap: var(--gap-s);

  button {
    display: flex;
    flex: 1 1 auto;
    align-items: center;
    justify-content: center;
    gap: var(--gap-xs);

    /* The border follows the text, green or red once answered. */
    border: 2px solid;
    border-radius: var(--radius-s);
    padding: var(--gap-s);
    font-weight: var(--bold);

    &[aria-disabled='true'] {
      cursor: default;
    }

    &[aria-disabled='false']:hover {
      background: var(--paper);
      box-shadow: var(--shadow-s);
    }

    &.right {
      background: var(--right-light);
      color: var(--right);
    }

    &.wrong {
      background: var(--wrong-light);
      color: var(--wrong);
    }
  }
}

.result {
  text-align: center;

  span {
    margin-top: var(--gap-m);
    font: 400 4rem/1 var(--display);
    display: block;
  }

  p {
    margin-top: 0;
  }
}

@media (width <= $small) {
  .wrap {
    grid-template-columns: 1fr;
    gap: var(--gap-xl);
  }

  .intro p {
    max-width: none;
    font-size: var(--font-m);
  }
}

@media (width <= $mobile) {
  .choices {
    flex-direction: column;
  }

  .progress span {
    width: 1.15rem;
  }
}
</style>
