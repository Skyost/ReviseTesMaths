<script setup lang="ts">
import { site } from '~/site/meta'

const title = 'Conditions d’utilisation'
const description = 'Les conditions d’utilisation de l’application Révise tes maths, du mini-quiz et des ressources pédagogiques.'
useSeoMeta({ title, description, ogTitle: title, ogDescription: description })
</script>

<template>
  <article class="legal">
    <NuxtLink to="/">
      <Icon name="lucide:arrow-left" />
      Retour à l’accueil
    </NuxtLink>
    <h1>{{ title }}</h1>
    <p>Dernière mise à jour le <time datetime="2026-12-17">17 décembre 2026</time>.</p>

    <h2>À quoi sert Révise tes maths&#8239;?</h2>
    <p>
      {{ site.name }} est une application pédagogique créée par {{ site.author }}, professeur agrégé de mathématiques.
      Ces conditions concernent l’application, son site de présentation et le mini-quiz.
      Tu peux t’entraîner sans créer de compte. Les résultats servent à guider tes révisions et ne constituent pas une note scolaire.
    </p>

    <h2>Accès et fonctionnement</h2>
    <p>
      La disponibilité de l’application et ses fonctionnalités peuvent évoluer.
      Les chapitres et leurs corrections sont utilisables hors ligne après le téléchargement de ta classe.
      Un accès à Internet est nécessaire pour télécharger ou mettre à jour les questions et consulter les cours en ligne.
      Les éventuels frais de connexion dépendent de ton forfait.
    </p>
    <p>
      Tes scores et tes réglages sont enregistrés localement. Un changement d’appareil ou la suppression des données de l’appli
      peut entraîner la perte de ta progression. Consulte la
      <NuxtLink to="/confidentialite/">politique de confidentialité</NuxtLink> pour en savoir plus.
    </p>

    <h2>Exercices et corrections</h2>
    <p>
      Les exercices complètent le travail en classe. Malgré le soin apporté aux énoncés, une erreur peut subsister.
      En cas de doute, vérifie le raisonnement avec ton cours ou ton professeur.
      Tu peux <a :href="`${site.github}/issues`">signaler un problème sur GitHub</a> ou
      <a :href="site.contact">contacter directement l’auteur</a>.
    </p>

    <h2>Utilisation et partage</h2>
    <p>
      Utilise le service dans le respect des autres et de son fonctionnement.
      Ne publie pas d’informations personnelles dans les signalements publics.
      Le <a :href="site.github">code source du projet</a> est disponible sous
      <a :href="`${site.github}/blob/main/LICENSE`">licence GNU GPL version 3</a>.
      Tu peux l’étudier, le modifier et le redistribuer dans les conditions de cette licence.
      Les ressources externes, dont les cours sur <a :href="site.lessons">Mes cours de maths</a>, restent soumises à leurs propres conditions.
    </p>

    <h2>Édition et hébergement</h2>
    <p>
      Le site est publié par <a :href="site.contact">{{ site.author }}</a>.
      GitHub, Inc. assure l’hébergement via GitHub Pages, avec Cloudflare pour la diffusion du site et des fichiers de questions.
      Les polices <a href="/licenses/luckiest-guy.txt">Luckiest Guy</a>, <a href="/licenses/nunito.txt">Nunito</a> et
      <a href="/licenses/caveat.txt">Caveat</a> ainsi que les icônes <a href="/licenses/lucide.txt">Lucide</a> et <a href="/licenses/bootstrap-icons.txt">Bootstrap Icons</a>
      sont fournies sous leurs licences respectives.
    </p>
  </article>
</template>
