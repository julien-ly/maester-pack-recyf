La mesure 20.4-EE du ReCyF v2.5 de l'ANSSI dit :

> « En lien avec la démarche d’amélioration continue, l’entité collecte les données de supervision et les évènements de sécurité utiles à la détection des scénarios principaux de menaces, conformément à la disposition prévue en 20.1-EE. Les journaux et évènements reflètent, la variété des activités du système d’information associées (par exemple : réseau, système, applicatif, utilisateur). »

Elle ne vise que les entités essentielles.

Ce test lit les catégories de journaux que propose le tenant (`microsoft.aadiam/diagnosticSettingsCategories`) et il est ignoré, avec la catégorie nommée, quand une catégorie déclarée dans `Recyf.CategoriesJournauxEntra` n'en fait pas partie, car [CISA.MS.AAD.4.1](https://maester.dev/docs/tests/CISA.MS.AAD.4.1) la laisserait de côté. Sinon, il lit les paramètres de diagnostic de Microsoft Entra ID (`microsoft.aadiam/diagnosticSettings`). Avec un seul paramètre, ou aucun, il exécute ce contrôle avec les catégories déclarées, passées comme `RequiredLogCategories`, et rapporte son verdict : le contrôle réussit quand chaque catégorie déclarée est activée dans au moins un paramètre. Avec deux paramètres ou plus, Maester 3.0.0 compte une catégorie comme activée même quand chacun la liste comme désactivée : le test décide alors lui-même, et réussit quand chaque catégorie déclarée est activée dans au moins un paramètre, le tableau nommant ceux qui l'exportent. Maester 3.1.0-rc04 corrige ce comptage. Le pack garde son tableau dès qu’il lit plusieurs paramètres. Seuls les paramètres que cette connexion peut lire sont évalués. Un refus d'Azure Resource Manager (401, 403) fait ignorer le test en nommant le rôle ; un autre code d'état, comme une limitation (429) ou une erreur du service (5xx), ou une erreur sans réponse le termine en erreur, sans verdict. Le test demande une connexion à Azure avec un rôle qui lit ces paramètres au niveau du tenant, et l'export des journaux de connexion demande Microsoft Entra ID P1.

Le ReCyF demande des journaux qui reflètent la variété des activités, sans nommer de catégorie : le test est ignoré quand le réglage ne reçoit pas de valeur. Déclarez les catégories que collecte votre supervision, par exemple `AuditLogs`, `SignInLogs`, `NonInteractiveUserSignInLogs`, `ServicePrincipalSignInLogs` et `ManagedIdentitySignInLogs`, dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategoriesJournauxEntra": ["AuditLogs", "SignInLogs"] }
```

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Une configuration active chaque catégorie de journal Microsoft Entra demandée. Ne sont pas lus : l'arrivée des journaux, la destination et ce qu'elle fait des journaux, leur conservation d'au moins trois mois (20.5-EE), qui peut les modifier, donc leur protection (20.6-EE), ni les journaux des autres services. C'est une preuve technique pour 20.4-EE, pour ces journaux de Microsoft Entra.

**Ce que signifie un échec.** Au moins une des catégories déclarées n'est activée dans aucun paramètre de diagnostic. Lisez le résultat sous **What Maester found**.

#### Correction

Suivez la correction de [CISA.MS.AAD.4.1](https://maester.dev/docs/tests/CISA.MS.AAD.4.1).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 20, mesure 20.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
