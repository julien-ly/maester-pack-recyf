Cette description vaut pour CIS Microsoft 365 v7. Le pack vérifie la version du référentiel et le nom de la fonction avant de retenir le résultat. Si le numéro a changé de sens en v8 ou si la correspondance reste incertaine, le test est ignoré.

La mesure 8.3-EE du ReCyF v2.5 de l'ANSSI dit :

> « Pour les accès visés à la mesure 8.2-EI/EE le mécanisme d’authentification est multifacteur et repose sur au moins un facteur de connaissance (par exemple : authentification avec une carte à puce et un code PIN). »

Les accès visés sont ceux qui passent par un système d'information tiers (mesure 8.1-EI/EE) et que les personnels et les prestataires autorisés par l'entité effectuent (mesure 8.2-EI/EE, qui renvoie à elle-même dans le texte de la version 2.5). La mesure ne vise que les entités essentielles. `MP.RECYF.1001` lit l'authentification multifacteur de tous les utilisateurs ; ce test lit celle des rôles d'administration.

Ce test exécute le contrôle intégré [CIS.M365.5.2.2.1](https://maester.dev/docs/tests/CIS.M365.5.2.2.1) et rapporte son verdict. Ce contrôle lit les stratégies d'accès conditionnel et réussit quand une stratégie activée exige l'authentification multifacteur, ou une force d'authentification, dans toutes les applications cloud, pour chacun de ces 15 rôles d'annuaire : Application Administrator, Authentication Administrator, Billing Administrator, Cloud Application Administrator, Conditional Access Administrator, Exchange Administrator, Global Administrator, Global Reader, Helpdesk Administrator, Password Administrator, Privileged Authentication Administrator, Privileged Role Administrator, Security Administrator, SharePoint Administrator et User Administrator. La stratégie doit avoir :

- aucune application dans sa liste d'exclusion ;
- aucun rôle exclu en dehors des deux rôles de synchronisation de l'annuaire ;
- aucune condition qui la restreigne : plateformes, emplacements, filtre d'appareils, types d'applications clientes, niveaux de risque ou flux d'authentification ;
- quand elle a plusieurs contrôles d'octroi, tous exigés ensemble, pas offerts en alternative.

Une stratégie qui ne s'applique qu'aux connexions ou aux utilisateurs à risque n'est pas comptée. L'accès conditionnel demande Microsoft Entra ID P1.

**Les rôles, pas tous les utilisateurs.** Le contrôle exige les 15 rôles dans la stratégie elle-même : par conception, une stratégie pour tous les utilisateurs ne compte pas. L'article et le modèle de Microsoft qui exigent l'authentification multifacteur pour les administrateurs listent 14 de ces rôles, sans Global Reader : une stratégie qui les suit tels quels échoue au contrôle. Une stratégie qui l'exige pour tous les utilisateurs est lue par `MP.RECYF.1001`, dans le même rapport.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Sauf si la stratégie les exclut, les comptes qui tiennent ces rôles doivent se connecter à toute application cloud avec l'authentification multifacteur, ou une force d'authentification, d'où qu'ils viennent, donc aussi depuis un système d'information tiers. C'est une preuve technique pour 8.3-EE, pour ces comptes seulement. Le contrôle ne lit pas les méthodes : il ne montre pas le facteur de connaissance qu'exige la mesure, qu'un mot de passe ou un code PIN apporte et qu'une méthode fondée sur la seule biométrie n'apporte pas. Ne sont pas évalués non plus :

- les utilisateurs, groupes et types d'invités ou d'utilisateurs externes que la stratégie exclut : un groupe exclu peut contenir n'importe quel nombre d'administrateurs, gardez donc la trace de qui est exclu et pourquoi, comme les comptes d'accès d'urgence ;
- un filtre d'applications, qui peut sortir des applications d'une stratégie pour toutes les applications cloud ;
- les méthodes qu'admet une force d'authentification : Microsoft documente qu'une force n'accorde pas toujours la revendication d'authentification multifacteur, et sa propriété `requirementsSatisfied` dit si elle le fait ;
- les rôles autres que ces 15 : Microsoft documente que l'accès conditionnel s'applique aux rôles intégrés, pas aux rôles limités à une unité administrative ni aux rôles personnalisés.

Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Aucune stratégie activée ne remplit toutes les conditions ci-dessus, par exemple parce qu'elle laisse de côté Global Reader ou vise tous les utilisateurs. Lisez le résultat du contrôle sous **What Maester found**.

**Ce qu'il faut garder.** Un téléchargement des journaux de connexion, dans le centre d'administration Microsoft Entra sous Entra ID > Monitoring & health > Sign-in logs > Download, montre pour chaque connexion les stratégies d'accès conditionnel qui se sont appliquées, ce que le contrôle ne lit pas. Choisissez JSON pour garder aussi les résultats des stratégies en mode rapport seul.

#### Correction

Suivez la correction de [CIS.M365.5.2.2.1](https://maester.dev/docs/tests/CIS.M365.5.2.2.1).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 8, mesures 8.1-EI/EE à 8.3-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Require multifactor authentication for administrators (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/conditional-access/policy-old-require-mfa-admin)

<!--- Results --->
%TestResult%
