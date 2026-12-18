<script setup lang="ts">
import { site } from '~/site/meta'
</script>

<template>
  <LegalPage
    title="Politique de confidentialité"
    description="Découvre quelles données restent sur ton appareil, à quoi servent les rapports d’erreurs et comment les désactiver."
    updated="2026-12-18"
  >
    <h2>Qui s’occupe de tes données&#8239;?</h2>
    <p>
      {{ site.author }}, professeur de mathématiques, édite le site et l’application {{ site.name }}.
      Il est responsable des traitements décrits ici. Tu peux <a :href="site.contact">le contacter</a>
      pour toute question sur ta vie privée.
    </p>

    <h2>Quand tu révises</h2>
    <p>
      L’application fonctionne sans compte. Elle ne te demande ni ton nom, ni ton adresse e-mail, ni le nom de ton établissement.
      Ta classe, les exercices téléchargés, tes préférences, tes scores, les dates de révision et de synchronisation,
      les échéances des pastilles de mémorisation et tes questions personnalisées restent sur ton appareil.
      L’appli utilise ces informations pour te permettre de réviser hors ligne et de retrouver ta progression.
    </p>
    <p>
      Tu peux exporter une série seule ou sauvegarder tes séries, tes scores, tes dates de révision et tes réglages dans un fichier JSON.
      Ce fichier est lisible en clair. Tu choisis où l’enregistrer et à qui le transmettre.
      Si tu choisis un service de stockage en ligne, ce service reçoit le fichier. L’application ne nous en envoie aucune copie.
      Supprimer l’application ne supprime pas les fichiers que tu as exportés.
    </p>
    <p>
      Si tu actives les rappels de révision, l’appli demande l’autorisation d’afficher des notifications
      et les programme sur cet appareil en fonction des chapitres à revoir.
    </p>
    <p>
      L’appli corrige tes réponses sur ton appareil. Elle ne transmet ni tes réponses ni tes scores à un serveur, à ton établissement ou à un enseignant.
      Les réponses de la série servent à afficher le bilan et la correction. L’appli ne crée pas d’historique détaillé de tes réponses.
    </p>
    <p>
      Tu peux désactiver les scores et les pastilles dans les paramètres. Pour effacer les données enregistrées,
      utilise les réglages de stockage de ton appareil ou supprime l’application et ses données.
      Les éventuelles sauvegardes de ton appareil dépendent des réglages de ton système.
    </p>

    <h2>Quand tu télécharges des questions</h2>
    <p>
      L’appli consulte la liste des classes et télécharge les exercices de la classe choisie, avec les automatismes et le calcul mental, sur {{ site.url }}.
      L’adresse du fichier demandé indique donc le niveau scolaire. Une connexion est nécessaire pour le premier téléchargement et les mises à jour.
      Tu peux désactiver le rafraîchissement automatique et lancer la synchronisation toi-même.
    </p>

    <h2>En cas de bug dans l’appli</h2>
    <p>
      Si l’appli rencontre une erreur, elle peut envoyer un rapport technique à {{ site.author }} pour l’aider à repérer et à corriger le bug.
      L’appli utilise Sentry pour transmettre ce rapport au serveur GlitchTip de l’auteur, sur <strong>glitch.skyost.eu</strong>.
    </p>
    <p>
      Le rapport peut indiquer l’heure de l’erreur, la version de l’appli, le système de ton appareil,
      le type d’erreur et les parties du code concernées. L’appli ne joint ni capture d’écran ni enregistrement de ta session.
      Le serveur reçoit ton adresse IP lors de la connexion.
    </p>
    <p>
      L’envoi est activé par défaut dans les versions qui proposent cette option.
      Pour l’arrêter, ouvre les <strong>Paramètres</strong> de l’appli et désactive <strong>Rapports d’erreurs</strong>.
      Ton choix prend effet immédiatement et reste enregistré sur cet appareil, même si tu restaures une sauvegarde.
      Si l’option n’apparaît pas, ta version de l’appli n’envoie pas de rapport.
    </p>

    <h2>Quand tu visites le site</h2>
    <p>
      Tes réponses au mini-quiz et ton score restent en mémoire dans ton navigateur pendant la partie.
      Recharge la page pour les effacer. Le site et l’application n’intègrent ni publicité ni outil de suivi publicitaire.
    </p>
    <p>
      Pour repérer les pages lentes, Cloudflare peut ajouter au site un script qui mesure les temps de chargement dans ton navigateur.
      Ces <a href="https://developers.cloudflare.com/web-analytics/data-metrics/data-origin-and-collection/">mesures de performance</a>
      portent sur les pages consultées et ne comprennent ni tes réponses au quiz ni ton score.
      Elles reposent sur l’intérêt légitime à améliorer le site et n’utilisent pas de cookies de mesure d’audience.
    </p>
    <p>
      Le site et les fichiers de questions sont hébergés par GitHub Pages et distribués via Cloudflare.
      Pour acheminer les requêtes et protéger le service, ces prestataires traitent des données techniques telles que
      l’adresse IP, le fichier demandé et l’heure de connexion.
      <a href="https://docs.github.com/fr/pages/getting-started-with-github-pages/what-is-github-pages#data-collection">GitHub Pages enregistre les adresses IP à des fins de sécurité</a>.
      Ces traitements reposent sur l’intérêt légitime à assurer le bon fonctionnement et la sécurité du service.
    </p>
    <p>
      Les prestataires peuvent traiter ces données en dehors de l’Union européenne, notamment aux États-Unis.
      Leurs politiques précisent les critères de conservation et les garanties appliquées aux transferts internationaux.
      Consulte les informations de
      <a href="https://docs.github.com/fr/site-policy/privacy-policies/github-general-privacy-statement">GitHub</a> et de
      <a href="https://www.cloudflare.com/fr-fr/privacypolicy/">Cloudflare</a>.
    </p>

    <h2>Si tu nous écris</h2>
    <p>
      Les liens vers les cours, le formulaire de contact et GitHub ouvrent des sites distincts, qui appliquent leurs propres politiques.
      Un message de contact est facultatif. Ton adresse de réponse et le contenu du message servent à traiter ta demande
      et sont conservés le temps nécessaire à son suivi. Cette utilisation repose sur l’intérêt légitime à répondre aux demandes d’aide.
      Les signalements sur GitHub sont publics. N’y indique aucune information personnelle.
    </p>

    <h2>Tes droits</h2>
    <p>
      Selon ta situation, tu peux demander l’accès à tes données, leur rectification, leur effacement ou la limitation de leur traitement,
      et t’opposer au traitement fondé sur l’intérêt légitime. Pour exercer tes droits,
      <a :href="site.contact">contacte {{ site.author }}</a>.
      Tu peux aussi <a href="https://www.cnil.fr/fr/adresser-une-plainte">adresser une réclamation à la CNIL</a>.
    </p>
  </LegalPage>
</template>
