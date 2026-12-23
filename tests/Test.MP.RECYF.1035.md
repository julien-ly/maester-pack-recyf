La mesure 11.B.4-EE du ReCyF v2.5 de l'ANSSI dit :

> « Les actions d'administration d’un cœur de confiance sont réalisées depuis des ressources dédiées exclusivement à l’administration de cœurs de confiance. »

Elle ne vise que les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. L'entité déclare dans `Recyf.GroupePostesAdministration` le groupe dont les appareils membres sont ses postes d'administration. Le test lit par Microsoft Graph les appareils du groupe, groupes imbriqués compris, puis les titulaires, actifs et éligibles, des rôles très privilégiés de Microsoft Entra de la base de référence de la CISA (`Get-MtRole -CisaHighlyPrivilegedRoles`), membres des groupes assignables à un rôle compris, actifs et éligibles, et, quand un groupe est membre éligible d'un tel groupe, ses membres actifs, groupes imbriqués compris, qui peuvent activer cette appartenance, et leurs connexions interactives réussies des 7 derniers jours : Microsoft Graph v1.0 ne sert ici que les connexions interactives. Il réussit quand chacune vient d'un appareil du groupe (`deviceDetail.deviceId`). Il échoue quand une connexion vient d'un autre appareil, et, sans écart avéré, demande une investigation quand une connexion ne porte aucun ID d'appareil, comme depuis une fenêtre InPrivate, ou quand une partie des titulaires n'a pas été lue : un groupe titulaire introuvable, un principal que Microsoft Graph ne rend pas, un groupe membre éligible dont les membres ne peuvent pas être lus, ou qui a lui-même des membres éligibles, que le test ne développe pas. Le tableau ne nomme que les comptes en écart ; un membre sans nom d'utilisateur principal y figure par son ID d'objet. Les comptes d'accès d'urgence de `EmergencyAccessAccounts` sont lus comme les autres, et marqués dans le tableau. Le résultat signale les groupes d’urgence introuvables.

Le test est ignoré quand le groupe n'existe pas ou n'a aucun appareil lisible, quand aucun utilisateur ne détient l'un des rôles, quand aucun titulaire lu ne s'est connecté avec succès dans les 7 derniers jours alors que tous ont été lus, et quand une lecture est refusée : la raison nomme l'autorisation qui manque. En délégué, le compte connecté doit aussi avoir un rôle qui lit tout cela, comme Lecteur général : les membres éligibles d'un groupe assignable à un rôle ne se lisent qu'avec Lecteur général ou Administrateur de rôle privilégié, ou en membre ou propriétaire du groupe, et Lecteur de sécurité ou Lecteur de rapports n'y suffisent pas. Une limitation (429), une erreur du service (5xx) ou une erreur sans code termine le test en erreur, sans verdict. Les journaux de connexion demandent Microsoft Entra ID P1 ; en mode application, Microsoft documente qu'une lecture des connexions peut échouer par intermittence avec « Neither tenant is B2C or tenant doesn't have premium license » sans Directory.Read.All, que le dépannage de cette erreur décrit. Les affectations éligibles de Privileged Identity Management demandent Microsoft Entra ID P2 ou Microsoft Entra ID Governance ; sans elles, le test lit les affectations actives seulement. Un groupe que Privileged Identity Management ne gère pas (« Resource type not supported for onboarding ») n'a pas de membre éligible. Le test est ignoré tant que le réglage ne nomme pas le groupe des postes d'administration. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.GroupePostesAdministration": "<ID d'objet du groupe>" }
```

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Dans les 7 derniers jours, les titulaires actuels des rôles très privilégiés de Microsoft Entra ne se sont connectés avec succès, de façon interactive, que depuis les postes d'administration du groupe. Ne sont pas lus : si ces postes servent exclusivement à l'administration de cœurs de confiance, que demande la mesure (`MP.RECYF.1046` lit leurs réglages), les connexions non interactives, les connexions plus anciennes, les anciens titulaires, les autres rôles et les autres annuaires, comme Active Directory. C'est une preuve technique pour 11.B.4-EE, pour les rôles très privilégiés de Microsoft Entra. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure vise l'administration d'un cœur de confiance, l'ensemble formé par un annuaire et les ressources par lesquelles on peut en prendre le contrôle (11.B.2-EE). Le glossaire du ReCyF définit un annuaire comme une « ressource logicielle centralisant des informations relatives aux utilisateurs, et parfois aux autres ressources d'un système d'information et fournissant des mécanismes d'identification et d'authentification » : lire Microsoft Entra ID comme un annuaire, et ses rôles très privilégiés comme l'administration de son cœur de confiance, est notre lecture. Le test lit d'où viennent les connexions, pas ce que font les postes.

**Ce que signifie un échec.** Au moins une connexion interactive réussie d'un titulaire est venue d'un appareil hors du groupe. Lisez le détail sous **What Maester found**.

#### Correction

Faites administrer Microsoft Entra ID depuis les seuls postes d'administration du groupe, par exemple avec une stratégie d'accès conditionnel qui exige un appareil de ce groupe pour les rôles très privilégiés, et retirez les rôles des comptes qui n'administrent pas.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 11, mesure 11.B.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Appareils à accès privilégié (Microsoft)](https://learn.microsoft.com/security/privileged-access-workstations/privileged-access-devices)

<!--- Results --->
%TestResult%
