<script setup lang="ts">
import { site } from '~/site/meta'

useSeoMeta({ title: 'Quiz de maths du collège au lycée' })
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
        <details>
          <summary>Est-ce qu’il faut créer un compte&#8239;?</summary>
          <p>Non. Tu choisis ta classe et tu peux commencer. Tu n’as pas besoin de donner ton nom, ton adresse e-mail ou le nom de ton établissement. L’appli ne contient aucune publicité.</p>
        </details>
        <details>
          <summary>Quelles classes sont disponibles&#8239;?</summary>
          <p>
            Les chapitres suivent les cours de sixième, cinquième, quatrième, troisième, seconde et première STMG de
            <a :href="site.lessons">Mes cours de maths</a>. Pour les automatismes, tu peux choisir un niveau de la sixième à la terminale, indépendamment de ta classe.
          </p>
        </details>
        <details>
          <summary>Comment réviser sans connexion&#8239;?</summary>
          <p>Connecte-toi une première fois pour télécharger les questions de ta classe. Les figures, les tableaux et les corrections restent ensuite sur ton appareil. Pour les mettre à jour, retrouve une connexion et choisis «&#8239;Synchroniser maintenant&#8239;» dans les paramètres.</p>
        </details>
        <details>
          <summary>Comment suivre mes progrès&#8239;?</summary>
          <p>À la fin de chaque série, tu peux relire chaque correction. Les applaudissements comptent tes bonnes réponses et les flammes indiquent combien de jours de suite tu as révisé. Tu peux masquer ces scores dans les paramètres.</p>
        </details>
        <details>
          <summary>À quoi servent les pastilles de couleur&#8239;?</summary>
          <p>Une pastille verte indique que ta dernière révision est encore récente. Quand elle devient rouge, c’est le moment de refaire une série. Plus tu as eu de bonnes réponses, plus l’appli attend avant de te proposer de revoir ce chapitre.</p>
        </details>
        <details>
          <summary>Qui a créé l’appli&#8239;?</summary>
          <p>
            C’est un projet de {{ site.author }}, professeur agrégé de mathématiques et auteur de
            <a :href="site.lessons">Mes cours de maths</a>. Tu as remarqué une erreur dans un exercice&#8239;?
            <a :href="site.contact">Écris-lui</a> en précisant la classe et le chapitre.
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

.links,
.code {
  display: flex;
  align-items: center;
  justify-content: center;
}

.links {
  flex-wrap: wrap;
  gap: 1.8rem;
}

.code {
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
