La mesure 8.3-EE du ReCyF v2.5 de l'ANSSI porte sur l'authentification des accès distants.

> « Pour les accès visés à la mesure 8.2-EI/EE le mécanisme d’authentification est multifacteur et repose sur au moins un facteur de connaissance (par exemple : authentification avec une carte à puce et un code PIN). »

Ces accès passent par un système d'information tiers (8.1-EI/EE) et sont réservés aux personnels et prestataires autorisés (8.2-EI/EE, qui renvoie à elle-même dans la version 2.5). `MP.RECYF.1001` vérifie la MFA pour tous les utilisateurs. Ce test porte sur les rôles d'administration.

**Ce que vérifie le test.** Avec CIS v7 comme avec CIS v8, le pack lit directement les stratégies d'accès conditionnel. `CIS.M365.5.2.2.1` sert uniquement à reconnaître le catalogue installé. Une stratégie activée doit exiger l'authentification multifacteur (MFA) ou une force d'authentification pour toutes les applications cloud, sans aucune exclusion par identifiant, même pour Microsoft Rights Management Services.

La stratégie peut cibler **tous les utilisateurs** (`All`) ou inclure explicitement les 15 rôles de référence. Le pack compare les identifiants des modèles de rôles. La liste comprend Application Administrator, Authentication Administrator, Billing Administrator, Cloud Application Administrator, Conditional Access Administrator, Exchange Administrator, Global Administrator, Global Reader, Helpdesk Administrator, Password Administrator, Privileged Authentication Administrator, Privileged Role Administrator, Security Administrator, SharePoint Administrator et User Administrator.

La même stratégie doit remplir toutes les conditions. Elle ne doit restreindre ni les plateformes, ni les emplacements, ni les appareils, ni les clients, ni les niveaux de risque, ni les flux d'authentification. Seuls les deux rôles de synchronisation de l'annuaire peuvent être exclus. Si plusieurs contrôles d'octroi sont sélectionnés, la stratégie doit les exiger ensemble (`AND`). Le mode rapport seul ne suffit pas. L'exclusion de Global Administrator écarte donc même une stratégie pour tous les utilisateurs.

L'accès conditionnel demande Microsoft Entra ID P1. Si Maester signale que les plans sont illisibles, le résultat ne porte que sur les stratégies autonomes.

Le test est réservé aux entités essentielles. Pour une entité importante (`EI`) ou sans valeur pour `Recyf.CategorieEntite`, il est ignoré (`Skipped`). Pour une entité essentielle, déclarez la catégorie dans `maester-config.json`.

```json
"GlobalSettings": { "Recyf.CategorieEntite": "EE" }
```

Le pack vérifie la version de CIS Microsoft 365 (7.0.0 ou 8.0.0) et la fonction attendue dans le catalogue. Une correspondance absente, ambiguë ou inconnue fait ignorer le test avant toute lecture de la configuration. Le rapport en donne la raison.

**Ce qu'une réussite étaye.** Une stratégie cible les rôles de référence, directement ou par le choix de tous les utilisateurs. Le pack ne recense pas les titulaires et n'évalue pas les filtres d'applications, qui peuvent réduire la portée réelle. Le test ne vérifie ni le passage par un système d'information tiers, ni le facteur de connaissance exigé par la mesure. Il ne déduit pas les exclusions de personnes, de groupes ou de catégories d'invités et d'utilisateurs externes. Il ne lit pas les méthodes admises par une force personnalisée. Vérifiez aussi sa propriété `requirementsSatisfied`, car une force ne garantit pas toujours une authentification multifacteur. Les identités et connexions hors du tenant Microsoft Entra restent hors du périmètre.

**Ce que signifie un échec.** Aucune stratégie lue ne remplit toutes les conditions. Une sélection limitée à 14 rôles qui omet Global Reader échoue. Deux stratégies qui se partagent les 15 rôles ne se complètent pas. Consultez le détail sous **What Maester found**.

**Ce qu'il faut garder.** Les journaux de connexion de Microsoft Entra indiquent les stratégies appliquées à chaque connexion. Exportez-les au format JSON pour conserver aussi les résultats du mode rapport seul. Documentez les exclusions, notamment celles des comptes d'accès d'urgence.

#### Correction

Vérifiez les exclusions de rôles et les contrôles d'octroi de la stratégie. Si vous ciblez les rôles plutôt que tous les utilisateurs, vérifiez les 15 modèles, dont Global Reader. Testez les changements en mode rapport seul avant activation. Vérifiez séparément le facteur de connaissance pour les accès visés par 8.3-EE.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 8, mesures 8.1-EI/EE à 8.3-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Require multifactor authentication for administrators (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/conditional-access/policy-old-require-mfa-admin)

<!--- Results --->
%TestResult%
