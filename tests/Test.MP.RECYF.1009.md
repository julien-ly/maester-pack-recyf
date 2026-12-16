La mesure 10.C.2-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Pour chaque utilisateur ou chaque processus automatique, l’entité n'attribue les droits d'accès qu’aux seules ressources nécessaires à la réalisation des activités et services de l’entité ou au maintien en condition opérationnelle ou de sécurité. »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute le contrôle intégré [CIS.M365.5.1.2.2](https://maester.dev/docs/tests/CIS.M365.5.1.2.2) et rapporte son verdict. Ce contrôle lit les autorisations par défaut des utilisateurs de Microsoft Entra ID (`allowedToCreateApps` dans `authorizationPolicy`) et réussit quand les utilisateurs ne peuvent pas inscrire d'applications. Microsoft documente que le réglage qui empêche les utilisateurs d'inscrire des applications les empêche de créer des inscriptions d'application, et que le rôle Application Developer peut rendre ce droit à des personnes choisies.

**Ce qu'une réussite étaye.** Par défaut, les utilisateurs ne peuvent pas inscrire d'applications : seuls ceux qui ont reçu un rôle qui le permet le peuvent. C'est une preuve technique pour 10.C.2-EI/EE, pour ce seul droit que Microsoft Entra ID donne par défaut aux utilisateurs membres. Le contrôle ne lit ni qui tient un rôle qui donne le droit d'inscrire des applications, ni les applications que des utilisateurs ont inscrites avant. Microsoft documente un réglage distinct, qui permet par défaut aux utilisateurs de créer des blueprints d'identité d'agent : le contrôle ne le lit pas. La mesure 10.C.2-EI/EE a quatre autres tests dans ce pack : `MP.RECYF.1003` pour les invités, `MP.RECYF.1010` pour le consentement des utilisateurs aux applications, `MP.RECYF.1030` pour les pipelines d'Azure DevOps et `MP.RECYF.1031` pour les permissions de base de l'organisation GitHub. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Les utilisateurs peuvent inscrire des applications, ce qui est le réglage par défaut. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [CIS.M365.5.1.2.2](https://maester.dev/docs/tests/CIS.M365.5.1.2.2). Avant de changer le réglage, donnez le rôle Application Developer aux personnes qui doivent inscrire des applications. Microsoft documente que ce rôle permet aussi à ses titulaires de consentir à des applications en leur propre nom quand le consentement des utilisateurs est coupé.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.C.2-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Restrict member users' default permissions (Microsoft Entra ID)](https://learn.microsoft.com/entra/fundamentals/users-default-permissions#restrict-member-users-default-permissions)
- [Restrict who can create applications and agents (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/role-based-access-control/delegate-app-roles#restrict-who-can-create-applications-and-agents)

<!--- Results --->
%TestResult%
