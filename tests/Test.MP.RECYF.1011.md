La mesure 11.A.7-EE du ReCyF v2.5 de l'ANSSI dit :

> « Lors de toute modification d'un compte d’administration (ajout, suppression, suspension ou modification des droits associés), l’entité vérifie que les droits d'accès aux ressources et fonctionnalités sont attribués en cohérence avec les besoins d'utilisation du compte. En particulier, afin de limiter la portée des droits individuels, ils sont attribués à chaque compte d’administration en les restreignant autant que possible au périmètre fonctionnel et technique de ce dernier. Pour ceci, il est recommandé d’octroyer les droits d’administration au travers des groupes dont les comptes d’administration sont membres. »

Elle ne vise que les entités essentielles.

Ce test exécute deux contrôles intégrés et les exige tous les deux :

- [CIS.M365.5.3.4](https://maester.dev/docs/tests/CIS.M365.5.3.4) lit les réglages de Privileged Identity Management du rôle Global Administrator ;
- [CIS.M365.5.3.5](https://maester.dev/docs/tests/CIS.M365.5.3.5) lit ceux du rôle Privileged Role Administrator.

Chaque contrôle réussit quand l'activation du rôle demande une approbation et qu'au moins un approbateur, utilisateur ou groupe, est désigné : les contrôles comptent les entrées et ne lisent pas qui appartient à un groupe. Le test échoue quand l'un des contrôles échoue, même si l'autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. Privileged Identity Management demande Microsoft Entra ID P2 ou Microsoft Entra ID Governance.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Lecture du rattachement.** Activer un rôle dans Privileged Identity Management l'ajoute au compte pour une durée : c'est une modification des droits associés au compte. L'approbation par un approbateur désigné est la vérification que demande la première phrase de la mesure, pour cette modification. C'est une lecture du texte, que l'ANSSI n'a pas confirmée.

**Ce qu'une réussite étaye.** Activer l'un des deux rôles demande l'approbation des approbateurs désignés dans ses réglages, utilisateurs ou groupes. Microsoft documente qu'un approbateur ne peut pas approuver sa propre demande d'activation, et qu'une demande non approuvée dans les 24 heures doit être refaite. C'est une preuve technique pour 11.A.7-EE, pour l'activation de ces deux rôles seulement. Les contrôles lisent les réglages des rôles : aucune activation n'est lue, ni qui l'a approuvée, ni si les approbateurs sont toujours les bonnes personnes. Une affectation active n'a pas besoin d'activation, donc l'approbation ne s'y applique pas, et ce pack ne lit pas les affectations actives des rôles à privilèges : une réussite ne dit pas que ces rôles passent par l'activation. Les autres rôles de Microsoft Entra, les rôles Azure et les groupes gérés dans Privileged Identity Management ne sont pas lus, ni la restriction des droits au périmètre du compte, la deuxième phrase de la mesure. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Activer au moins un des deux rôles ne demande pas d'approbation, ou en demande une sans approbateur désigné. Dans le second cas, Microsoft documente que les Privileged Role Administrators et les Global Administrators actifs deviennent les approbateurs par défaut : le contrôle échoue quand même, car il attend des approbateurs désignés. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez la correction de [CIS.M365.5.3.4](https://maester.dev/docs/tests/CIS.M365.5.3.4) et celle de [CIS.M365.5.3.5](https://maester.dev/docs/tests/CIS.M365.5.3.5). Microsoft recommande au moins deux approbateurs, et prévient que le tenant est bloqué quand tous les Privileged Role Administrators et Global Administrators sont éligibles sans qu'aucun soit actif, que l'approbation est exigée et qu'aucun approbateur n'est configuré : gardez des comptes d'accès d'urgence et désignez des approbateurs.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 11, mesure 11.A.7-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Configure Microsoft Entra role settings in Privileged Identity Management](https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-how-to-change-default-settings)
- [Approve or deny requests for Microsoft Entra roles in Privileged Identity Management](https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-approval-workflow)

<!--- Results --->
%TestResult%
