La mesure 20.4-EE du ReCyF v2.5 de l'ANSSI dit :

> « En lien avec la démarche d’amélioration continue, l’entité collecte les données de supervision et les évènements de sécurité utiles à la détection des scénarios principaux de menaces, conformément à la disposition prévue en 20.1-EE. Les journaux et évènements reflètent, la variété des activités du système d’information associées (par exemple : réseau, système, applicatif, utilisateur). »

Elle ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [MT.1100](https://maester.dev/docs/tests/MT.1100) et rapporte son verdict. Ce contrôle lit les paramètres de diagnostic de Microsoft Intune (`microsoft.intune/diagnosticSettings`) et réussit quand au moins l'un d'eux est configuré pour exporter la catégorie `AuditLogs` vers un espace de travail Log Analytics, un compte de stockage ou un hub d'événements. Le test est ignoré quand le contrôle ne rend pas de verdict, faute de licence ou de connexion à Azure par exemple.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Un export des journaux d'audit de Microsoft Intune, qui enregistrent les changements de sa configuration, est configuré vers une destination où la supervision peut les collecter. Ne sont pas lus : l'arrivée des journaux, les autres catégories de journaux d'Intune, la destination et ce qu'elle fait des journaux, leur conservation (20.5-EE) et qui peut les modifier (20.6-EE). C'est une preuve technique pour 20.4-EE, pour les journaux d'audit d'Intune.

**Ce que signifie un échec.** Aucun paramètre de diagnostic de Microsoft Intune n'est configuré pour exporter ses journaux d'audit vers une destination. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [MT.1100](https://maester.dev/docs/tests/MT.1100).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 20, mesure 20.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
