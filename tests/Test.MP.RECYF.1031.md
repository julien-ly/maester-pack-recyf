La mesure 10.C.2-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Pour chaque utilisateur ou chaque processus automatique, l’entité n'attribue les droits d'accès qu’aux seules ressources nécessaires à la réalisation des activités et services de l’entité ou au maintien en condition opérationnelle ou de sécurité. »

Elle vise les entités importantes et les entités essentielles. Elle a quatre autres tests dans ce pack : `MP.RECYF.1003` pour les invités, `MP.RECYF.1009` pour l'inscription d'applications, `MP.RECYF.1010` pour le consentement des utilisateurs aux applications et `MP.RECYF.1030` pour les pipelines d'Azure DevOps.

Ce test exécute trois contrôles intégrés et les exige tous :

- [CIS.GH.1.2.2](https://maester.dev/docs/tests/CIS.GH.1.2.2) réussit quand les membres ne peuvent pas créer de dépôts publics ou privés ; il montre la création de dépôts internes, d'une organisation d'entreprise, sans la juger ;
- [CIS.GH.1.3.2](https://maester.dev/docs/tests/CIS.GH.1.3.2) réussit quand les membres ne peuvent pas créer d'équipes ;
- [CIS.GH.1.3.8](https://maester.dev/docs/tests/CIS.GH.1.3.8) réussit quand la permission de base des membres sur les dépôts vaut `none` ou `read` : avec `read`, chaque membre lit tous les dépôts de l'organisation.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. Le test demande une connexion à GitHub.

**Ce qu'une réussite étaye.** Les membres de l'organisation GitHub ont sur les dépôts une permission de base `none` ou `read`, et ne peuvent créer ni dépôt public ou privé, ni équipe. La création de dépôts internes, que le contrôle montre, n'est pas jugée. Ne sont pas lus : les droits donnés ensuite dépôt par dépôt ou équipe par équipe, les règles des dépôts, les réglages des Actions et les jetons. `CIS.GH.1.2.3` et `CIS.GH.1.2.4` ne sont pas repris : quand les membres peuvent supprimer des dépôts ou des tickets, ces contrôles demandent une revue manuelle au lieu d'échouer. C'est une preuve technique pour 10.C.2-EI/EE, pour l'organisation GitHub. Les organisations GitHub autres que celle à laquelle Maester se connecte, et les autres plateformes de développement, ne sont pas lues.

**Ce que signifie un échec.** Les membres peuvent créer des dépôts publics ou privés, ou des équipes, ou leur permission de base sur les dépôts va au-delà de `read`. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez les corrections de [CIS.GH.1.2.2](https://maester.dev/docs/tests/CIS.GH.1.2.2), [CIS.GH.1.3.2](https://maester.dev/docs/tests/CIS.GH.1.3.2) et [CIS.GH.1.3.8](https://maester.dev/docs/tests/CIS.GH.1.3.8).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.C.2-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
