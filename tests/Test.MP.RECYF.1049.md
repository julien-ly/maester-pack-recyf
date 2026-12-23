La mesure 20.4-EE du ReCyF v2.5 de l'ANSSI dit :

> « En lien avec la démarche d’amélioration continue, l’entité collecte les données de supervision et les évènements de sécurité utiles à la détection des scénarios principaux de menaces, conformément à la disposition prévue en 20.1-EE. Les journaux et évènements reflètent, la variété des activités du système d’information associées (par exemple : réseau, système, applicatif, utilisateur). »

Elle ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [MT.1100](https://maester.dev/docs/tests/MT.1100) et rapporte son verdict. Le contrôle recherche la catégorie `AuditLogs` activée dans les paramètres de diagnostic Intune (`microsoft.intune/diagnosticSettings`).

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Au moins un paramètre de diagnostic Intune que cette connexion peut lire active AuditLogs. Le type de destination ne détermine pas le verdict. MT.1100 nomme Log Analytics, les comptes de stockage et les hubs d’événements. Une autre destination peut apparaître comme Unknown. Un groupe de catégories seul ne compte pas comme une entrée AuditLogs explicite. La réception effective reste hors du contrôle.

**Ce que signifie un échec.** Le contrôle n’a trouvé aucune catégorie AuditLogs activée dans les paramètres lus.

#### Correction

Suivez la correction de [MT.1100](https://maester.dev/docs/tests/MT.1100).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 20, mesure 20.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
