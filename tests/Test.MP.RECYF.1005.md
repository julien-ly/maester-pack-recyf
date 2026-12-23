La mesure 8.3-EE du ReCyF v2.5 de l'ANSSI dit :

> « Pour les accès visés à la mesure 8.2-EI/EE le mécanisme d’authentification est multifacteur et repose sur au moins un facteur de connaissance (par exemple : authentification avec une carte à puce et un code PIN). »

Les accès visés sont ceux qui passent par un système d'information tiers (mesure 8.1-EI/EE) et que les personnels et les prestataires autorisés par l'entité effectuent (mesure 8.2-EI/EE, qui renvoie à elle-même dans le texte de la version 2.5). La mesure ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [MT.1008](https://maester.dev/docs/tests/MT.1008) et rapporte son verdict. Ce contrôle lit les stratégies d'accès conditionnel activées, laisse de côté celles qui répondent au risque de l'utilisateur ou de la connexion, ou qui exigent un changement de mot de passe ou la correction des risques, et réussit quand l'une :

- compte l'authentification multifacteur parmi ses contrôles d'octroi, ou une force d'authentification dont `requirementsSatisfied` comprend l'authentification multifacteur ;
- s'applique à tous les utilisateurs, ou à chacun de 14 rôles d'annuaire : Global Administrator, Application Administrator, Authentication Administrator, Billing Administrator, Cloud Application Administrator, Conditional Access Administrator, Exchange Administrator, Helpdesk Administrator, Password Administrator, Privileged Authentication Administrator, Privileged Role Administrator, Security Administrator, SharePoint Administrator et User Administrator ;
- vise la Windows Azure Service Management API, les Microsoft Admin Portals ou toutes les applications cloud.

L'accès conditionnel demande Microsoft Entra ID P1.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

Le test vérifie d’abord que les stratégies d’accès conditionnel sont lisibles. Un refus de lecture fait ignorer le test et une autre erreur interrompt le contrôle.

**Ce qu'une réussite étaye.** Sauf si la stratégie les exclut ou offre un autre contrôle en alternative, les connexions aux services qu'elle vise exigent l'authentification multifacteur. Microsoft documente que la Windows Azure Service Management API couvre Azure Resource Manager et le portail Azure, donc aussi le centre d'administration Microsoft Entra, et à travers eux des outils comme Azure PowerShell et Azure CLI, mais pas Microsoft Graph PowerShell ni Azure DevOps ; et que les Microsoft Admin Portals sont le centre d'administration Exchange, le portail Azure, le portail Microsoft Office 365 et le centre de sécurité et de conformité Microsoft 365. C'est une preuve technique pour 8.3-EE, pour les connexions à ces services. Le contrôle ne lit pas les méthodes : il ne montre pas le facteur de connaissance qu'exige la mesure. Ne sont pas évalués non plus :

- les utilisateurs, groupes, rôles et types d'invités ou d'utilisateurs externes que la stratégie exclut, et les applications qu'elle exclut, par liste ou par filtre, quand elle vise toutes les applications cloud ;
- les conditions de la stratégie, comme les plateformes ou les emplacements ;
- la façon dont ses contrôles d'octroi se combinent : une stratégie qui accepte l'authentification multifacteur ou un autre contrôle, comme un appareil conforme, réussit le contrôle, sans que le multifacteur soit exigé.

Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Aucune stratégie activée ne remplit ces conditions. Lisez le résultat du contrôle sous **What Maester found**.

**Ce qu'il faut garder.** Un téléchargement des journaux de connexion, dans le centre d'administration Microsoft Entra sous Entra ID > Monitoring & health > Sign-in logs > Download, montre pour chaque connexion les stratégies d'accès conditionnel qui se sont appliquées, ce que le contrôle ne lit pas. Choisissez JSON pour garder aussi les résultats des stratégies en mode rapport seul.

#### Correction

Suivez l'article de Microsoft [Require MFA for Azure management](https://learn.microsoft.com/entra/identity/conditional-access/policy-old-require-mfa-azure-mgmt) : la page de [MT.1008](https://maester.dev/docs/tests/MT.1008) ne donne pas d'étapes.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 8, mesures 8.1-EI/EE à 8.3-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Conditional Access: Target resources (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/conditional-access/concept-conditional-access-cloud-apps)

<!--- Results --->
%TestResult%
