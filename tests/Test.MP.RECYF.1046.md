La mesure 19.4-EE du ReCyF v2.5 de l'ANSSI dit :

> « Le poste physique utilisé pour effectuer des actions d'administration est utilisé exclusivement pour réaliser des actions d’administration. »

Elle ne vise que les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. L'entité déclare dans `Recyf.GroupePostesAdministration` le groupe dont les appareils membres sont ses postes d'administration, le même que pour `MP.RECYF.1035`. Le test lit par Microsoft Graph les appareils Windows du groupe, groupes imbriqués compris, leur inscription dans Intune, et les stratégies du catalogue de paramètres d'Intune qui leur sont affectées. Une stratégie est certaine quand elle atteint le poste sans condition : affectée à tous les appareils ou à un groupe dont il est membre, sans filtre. Elle est incertaine quand elle vise tous les utilisateurs ou un groupe qui contient des utilisateurs (le test ne lit pas qui se connecte au poste), ou quand un filtre d'affectation peut écarter le poste : Intune fait primer un filtre d'exclusion sur une affectation sans filtre, qui prime sur un filtre d'inclusion, donc un seul filtre d'exclusion parmi les affectations qui atteignent le poste, ou des filtres d'inclusion partout, la rendent incertaine. Une exclusion de groupe sans filtre écarte la stratégie ; avec un filtre, elle la rend incertaine. Il réussit quand chaque poste reçoit trois réglages : App Control for Business en mode appliqué (contrôles intégrés sans mode audit, ou stratégie de base XML téléversée avec `Enabled:UMCI`, sans `Enabled:Audit Mode` ni règle Allow sur tous les fichiers), le pare-feu Windows activé pour les profils domaine, privé et public, et la protection réseau de Microsoft Defender en mode blocage.

Le test échoue quand un poste du groupe n'est pas inscrit dans Intune, ou qu'un réglage manque, est en mode audit, désactivé ou en conflit entre deux stratégies certaines ; pour App Control, le conflit est celui de deux stratégies à contrôles intégrés dont l'une est en mode appliqué et l'autre en mode audit. Il demande une investigation quand une stratégie incertaine porte un autre état que l'état certain du réglage, ou porte seule le réglage, quand un appareil du groupe n'a pas d'ID d'appareil ou n'a pas de système renseigné, quand le mode d'App Control ne peut pas être lu, dont une stratégie à contrôles intégrés au mode illisible à côté d'une stratégie en mode appliqué, quand la stratégie XML a une règle Allow sur tous les fichiers, ne vise que le noyau, sans `Enabled:UMCI`, ou complète une autre stratégie, ou quand un profil Endpoint protection ou personnalisé, d'un type plus ancien que le test ne lit pas, peut atteindre le poste et porter le réglage ; ces profils sont classés comme les stratégies. Les appareils du groupe dont le système renseigné n'est pas Windows ne sont pas lus. Un refus de Microsoft Graph fait ignorer le test en nommant les autorisations ; une limitation (429), une erreur du service (5xx) ou une erreur sans code le termine en erreur, sans verdict. Le test demande Microsoft Intune Plan 1. Le test est ignoré tant que le réglage ne nomme pas le groupe des postes d'administration. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.GroupePostesAdministration": "<ID d'objet du groupe>" }
```

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Chaque poste d'administration Windows du groupe est inscrit dans Intune et reçoit App Control for Business appliqué, le pare-feu Windows activé pour tous les réseaux et la protection réseau en mode blocage. Ne sont pas lus : la liste des applications que permet App Control, les règles du pare-feu, l'état réel des postes, ce que font leurs utilisateurs, et les postes qui ne sont pas dans le groupe. C'est une preuve technique pour 19.4-EE, pour les postes d'administration Windows du groupe. Un poste du groupe qu'Intune ne gère pas fait échouer le test ; les appareils hors du groupe, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Interprétation.** La mesure demande que le poste d'administration ne serve qu'aux actions d'administration. App Control for Business limite les applications qui peuvent tourner sur le poste : lire ce contrôle des applications, appliqué avec le pare-feu et la protection réseau, comme une condition de cet usage exclusif est notre lecture. Le test ne lit pas la liste des applications permises, donc il ne montre pas que seules des applications d'administration tournent.

**Ce que signifie un échec.** Au moins un poste d'administration du groupe n'est pas inscrit dans Intune, ou il lui manque au moins un des trois réglages. Lisez le détail sous **What Maester found**.

#### Correction

Affectez au groupe des postes d'administration une stratégie App Control for Business en mode appliqué, une stratégie de pare-feu qui l'active pour les profils domaine, privé et public, et une stratégie antivirus qui règle la protection réseau en mode blocage ; inscrivez dans Intune les postes qui ne le sont pas.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 19, mesure 19.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [App Control for Business et Microsoft Intune](https://learn.microsoft.com/intune/intune-service/protect/endpoint-security-app-control-policy)

<!--- Results --->
%TestResult%
