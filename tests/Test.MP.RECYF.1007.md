Les mesures 9.3-EI/EE et 9.4-EE du ReCyF v2.5 de l'ANSSI disent :

> « L’entité met en œuvre des mesures organisationnelles ou techniques visant à empêcher la connexion des ressources matérielles autres que celles identifiées à la mesure 9.1-EI/EE sur ses systèmes d’information. »

> « L’entité met en œuvre des mesures organisationnelles ou techniques visant à empêcher la connexion des ressources matérielles autres que celles identifiées à la mesure 9.2-EE sur ses systèmes d’information. »

La mesure 9.1-EI/EE laisse l'entité définir les ressources matérielles autorisées à se connecter, ses équipements personnels compris ; pour une entité essentielle, la mesure 9.2-EE ne laisse se connecter que les ressources dont l'entité, ou le prestataire qu'elle a mandaté, assure la gestion. 9.3-EI/EE vise les entités importantes et les entités essentielles, 9.4-EE les seules entités essentielles. Ce test tourne pour toutes : chez une entité importante, son résultat paraît aussi sous 9.4-EE, qui ne la vise pas.

Ce test exécute le contrôle intégré [MT.1014](https://maester.dev/docs/tests/MT.1014) et rapporte son verdict. Ce contrôle lit les stratégies d'accès conditionnel activées et réussit quand l'une :

- exige un appareil marqué comme conforme ou un appareil joint hybride à Microsoft Entra : quand la stratégie a aussi un autre contrôle d'octroi intégré, comme l'authentification multifacteur, tous ses contrôles doivent être exigés ensemble, pas offerts en alternative. Une force d'authentification, des conditions d'utilisation ou un contrôle personnalisé ne sont pas comptés : une stratégie qui accepte l'un d'eux ou un appareil conforme réussit ;
- s'applique à tous les utilisateurs, ou à chacun de 14 rôles d'annuaire : Global Administrator, Application Administrator, Authentication Administrator, Billing Administrator, Cloud Application Administrator, Conditional Access Administrator, Exchange Administrator, Helpdesk Administrator, Password Administrator, Privileged Authentication Administrator, Privileged Role Administrator, Security Administrator, SharePoint Administrator et User Administrator, et n'exclut aucun de ces rôles ;
- vise toutes les applications cloud.

L'accès conditionnel demande Microsoft Entra ID P1.

**Ce qu'une réussite étaye.** Sauf si la stratégie les exclut ou offre une alternative que le contrôle ne compte pas, les comptes qui tiennent ces rôles ne peuvent se connecter aux applications cloud de Microsoft Entra, portails d'administration compris, que depuis un appareil marqué comme conforme ou joint hybride à Microsoft Entra : un appareil inscrit dans Intune et conforme, ou joint à l'annuaire de l'entité. C'est une preuve technique pour 9.3-EI/EE et 9.4-EE, pour ces connexions seulement ; une stratégie pour tous les utilisateurs l'étend à toutes les connexions. Ce qui rend un appareil conforme se règle dans Microsoft Intune, ou chez un partenaire de conformité intégré à Intune, que le contrôle ne lit pas, et Microsoft documente que les paramètres d'accès inter-tenant peuvent faire confiance aux appareils conformes ou joints hybrides de l'organisation d'origine d'un invité. Ne sont pas évalués :

- les utilisateurs, groupes et types d'invités ou d'utilisateurs externes que la stratégie exclut ;
- les conditions de la stratégie : une stratégie limitée à une plateforme, ou aux connexions depuis certains emplacements, réussit ;
- les applications que la stratégie exclut, par liste ou par filtre, tant qu'elle vise toutes les applications cloud ;
- une force d'authentification, des conditions d'utilisation ou un contrôle personnalisé offerts en alternative à l'appareil ;
- pour une stratégie qui vise des rôles plutôt que tous les utilisateurs, les rôles autres que ces 14, comme Global Reader, et les attributions de rôles auxquelles une telle stratégie ne s'applique pas : Microsoft documente que l'accès conditionnel s'applique aux rôles intégrés, pas aux rôles limités à une unité administrative ni aux rôles personnalisés ;
- la liste des ressources autorisées que l'entité définit en 9.1-EI/EE.

Un appareil conforme ou joint hybride n'est pas forcément un poste dédié à l'administration : ce test n'étaye pas les mesures 19.4-EE et 11.B.4-EE. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Aucune stratégie activée ne remplit ces conditions. Lisez le résultat du contrôle sous **What Maester found**.

**Ce qu'il faut garder.** Un téléchargement des journaux de connexion, dans le centre d'administration Microsoft Entra sous Entra ID > Monitoring & health > Sign-in logs > Download, montre pour chaque connexion les stratégies d'accès conditionnel qui se sont appliquées, ce que le contrôle ne lit pas. Choisissez JSON pour garder aussi les résultats des stratégies en mode rapport seul.

#### Correction

Suivez l'article de Microsoft [Require compliant device or Microsoft Entra hybrid joined device for administrators](https://learn.microsoft.com/entra/identity/conditional-access/policy-alt-admin-device-compliand-hybrid) : la page de [MT.1014](https://maester.dev/docs/tests/MT.1014) ne donne pas d'étapes.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 9, mesures 9.1-EI/EE à 9.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
