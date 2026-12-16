La mesure 20.4-EE du ReCyF v2.5 de l'ANSSI dit :

> « En lien avec la démarche d’amélioration continue, l’entité collecte les données de supervision et les évènements de sécurité utiles à la détection des scénarios principaux de menaces, conformément à la disposition prévue en 20.1-EE. Les journaux et évènements reflètent, la variété des activités du système d’information associées (par exemple : réseau, système, applicatif, utilisateur). »

Elle ne vise que les entités essentielles.

Ce test exécute trois contrôles intégrés et les exige tous :

- [CIS.M365.6.1.1](https://maester.dev/docs/tests/CIS.M365.6.1.1) réussit quand `AuditDisabled` vaut `False` dans la configuration de l'organisation, donc quand l'audit des boîtes aux lettres est activé par défaut pour chaque boîte ;
- [CIS.M365.6.1.2](https://maester.dev/docs/tests/CIS.M365.6.1.2) lit chaque boîte aux lettres d'utilisateur et réussit quand l'audit y est activé et que les actions auditées pour les administrateurs, les délégués et les propriétaires comprennent celles que recommande le référentiel du CIS, `MailItemsAccessed` compris ;
- [CIS.M365.6.1.3](https://maester.dev/docs/tests/CIS.M365.6.1.3) réussit quand aucun compte ne contourne la journalisation de l'audit des boîtes aux lettres.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. Le test demande une connexion à Exchange Online, et il lit chaque boîte : il est long sur un tenant qui en a beaucoup.

**Un prérequis de cette mise en œuvre.** La mesure demande de collecter des journaux qui reflètent notamment les activités applicatives et des utilisateurs. Ce test montre qu'une source de ces journaux existe pour les boîtes aux lettres des utilisateurs, ce que la mesure n'exige pas en tant que tel ; il ne montre pas que la supervision la collecte.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** L'accès aux boîtes aux lettres des utilisateurs, par leurs propriétaires, leurs délégués et les administrateurs, est journalisé pour les actions que recommande le référentiel du CIS. C'est une preuve technique pour 20.4-EE, comme prérequis de cette mise en œuvre et pour les boîtes aux lettres des utilisateurs seulement : les autres boîtes et l'accès aux autres applications ne sont pas lus, ni la collecte par la supervision, ni la conservation d'au moins trois mois (20.5-EE). Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus.

**Ce que signifie un échec.** L'audit des boîtes aux lettres est désactivé pour l'organisation, la boîte d'un utilisateur n'audite pas une action que recommande le référentiel, ou un compte contourne l'audit. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez les corrections de [CIS.M365.6.1.1](https://maester.dev/docs/tests/CIS.M365.6.1.1), [CIS.M365.6.1.2](https://maester.dev/docs/tests/CIS.M365.6.1.2) et [CIS.M365.6.1.3](https://maester.dev/docs/tests/CIS.M365.6.1.3).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 20, mesure 20.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
