La mesure 10.C.2-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Pour chaque utilisateur ou chaque processus automatique, l’entité n'attribue les droits d'accès qu’aux seules ressources nécessaires à la réalisation des activités et services de l’entité ou au maintien en condition opérationnelle ou de sécurité. »

Elle vise les entités importantes et les entités essentielles. Elle a quatre autres tests dans ce pack : `MP.RECYF.1003` pour les invités, `MP.RECYF.1009` pour l'inscription d'applications, `MP.RECYF.1010` pour le consentement des utilisateurs aux applications et `MP.RECYF.1031` pour les permissions de base de l'organisation GitHub.

Ce test exécute trois contrôles intégrés et les exige tous :

- [AZDO.1016](https://maester.dev/docs/tests/AZDO.1016) réussit quand la portée d'autorisation des travaux des pipelines hors publication est limitée au projet en cours ;
- [AZDO.1017](https://maester.dev/docs/tests/AZDO.1017) réussit quand celle des pipelines de publication classiques l'est aussi ;
- [AZDO.1018](https://maester.dev/docs/tests/AZDO.1018) réussit quand les pipelines YAML ne peuvent atteindre que les dépôts qu'ils référencent explicitement.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. Les trois contrôles lisent les réglages de pipeline de l'organisation, pas ceux d'un projet. Le test demande une connexion à Azure DevOps. Le pack NIS2 lit en plus quatre contrôles de pipeline (variables à la mise en file, pull requests de duplications, tâches du Marketplace, arguments des tâches shell) : ils ne lisent pas des droits, donc ce test ne les reprend pas.

**Ce qu'une réussite étaye.** Les travaux des pipelines de l'organisation s'exécutent avec l'identité de leur projet, et non avec celle de toute l'organisation, et un pipeline YAML n'atteint que les dépôts qu'il référence : la portée par défaut des droits de ce processus automatique est réduite. Microsoft documente que l'identité d'un projet peut recevoir des droits explicites sur les ressources d'un autre projet : ces droits ne sont pas lus. Ne sont pas lus non plus : les réglages de chaque projet, les agents, les connexions de service, les droits des utilisateurs, ni ce qui est vraiment nécessaire à chaque pipeline. C'est une preuve technique pour 10.C.2-EI/EE, pour les pipelines de l'organisation. Les organisations Azure DevOps autres que celle à laquelle Maester se connecte, et les plateformes de développement hors de Microsoft, ne sont pas lues.

**Ce que signifie un échec.** Au moins un de ces réglages de pipeline est désactivé dans l'organisation. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez les corrections de [AZDO.1016](https://maester.dev/docs/tests/AZDO.1016), [AZDO.1017](https://maester.dev/docs/tests/AZDO.1017) et [AZDO.1018](https://maester.dev/docs/tests/AZDO.1018).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.C.2-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
