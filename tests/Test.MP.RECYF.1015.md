La mesure 4.2-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité définit et met en œuvre un programme de sensibilisation à la sécurité numérique de l’ensemble des utilisateurs. Ce programme doit comporter des actions tout au long de la présence des utilisateurs dans l’entité. »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. Il lit les simulations automatisées de la formation à la simulation d'attaque par Microsoft Graph v1.0, et ses campagnes de formation par Microsoft Graph beta, seule version qui les donne, et il réussit quand l'une des deux lectures compte. Une simulation automatisée compte quand son état est `running`, que sa dernière exécution réussie (`succeeded` dans `simulationAutomations/{id}/runs`) date de moins de `Recyf.JoursSensibilisation` jours et que sa prochaine exécution, à venir, tombe au plus `Recyf.JoursSensibilisation` jours après la dernière. Un état inconnu ou une date de début illisible pour une exécution réussie appelle une vérification si aucune autre activité ne suffit. Si la requête `runs` échoue, le test est ignoré sur HTTP 401 ou 403 avec un rappel de la permission `AttackSimulation.Read.All`. Toute autre erreur de cette requête donne `Error`. Une campagne de formation compte quand elle a été lancée dans cette durée, qu'elle est en cours ou terminée, qu'elle vise tous les utilisateurs et qu'elle n'a aucune exclusion, quelle que soit sa forme (adresses, carnet d'adresses ou autre). Ses cibles sont lues pour chaque campagne qui compterait par sa date et son état, par les requêtes que Microsoft documente pour elles (`trainingCampaigns/{id}/includedAccountTarget` et `excludedAccountTarget`) : la liste des campagnes peut les rendre vides. Une exclusion que Microsoft Graph ne rend pas, ou qu'il rend de type `unknown` sans adresse, n'est pas établie : les cibles de la campagne restent inconnues, et elle ne compte jamais. Le 16 décembre 2026, le tenant réel utilisé comme lab n'avait aucune campagne de formation : la réponse de Microsoft Graph pour une campagne sans exclusion n'a pas été vue, et cette règle reste à confirmer sur une campagne réelle.

Quand les campagnes de formation ne peuvent pas être lues, le test décide sur les seules simulations automatisées, et demande une investigation quand aucune ne compte ; il la demande aussi quand aucune activité ne compte et que les cibles d'une campagne lancée dans la durée n'ont pas pu être lues. Un refus d'accès fait ignorer le test, en nommant AttackSimulation.Read.All, et une limitation (429), une erreur du service (5xx) ou une erreur sans code le termine en erreur, sans verdict ; seul un service qui ne sert pas les campagnes (400, 404) fait décider le test sur les simulations, et une cible introuvable (404) reste inconnue. Il échoue quand ni simulation automatisée ni campagne ne compte. Il lit qu'une campagne a été affectée à tous les utilisateurs, pas que chacun l'a suivie. La formation à la simulation d'attaque demande Microsoft Defender for Office 365 Plan 2, et la lecture demande AttackSimulation.Read.All, que Connect-Maester ne demande pas.

Le ReCyF ne fixe pas de durée : le pack n'a donc pas de valeur par défaut, et le test est ignoré quand le réglage ne reçoit pas de valeur. Déclarez-le, de 1 à 730 jours, dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.JoursSensibilisation": <jours> }
```

**Ce qu'une réussite étaye.** La formation à la simulation d'attaque a réussi une simulation automatisée dans la durée que déclare l'entité, avec sa prochaine exécution au plus cette durée après, ou elle a lancé dans cette durée une campagne de formation qui vise tous les utilisateurs, sans exclusion établie. Ne sont pas lus : les utilisateurs que la simulation a touchés, ceux qui ont suivi une formation, la sensibilisation des nouveaux arrivants, ce que les utilisateurs ont retenu, et les actions de sensibilisation hors de Microsoft Defender for Office 365. C'est une preuve technique pour 4.2-EI/EE, pour la formation à la simulation d'attaque. Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus.

**Interprétation.** La mesure demande un programme de sensibilisation de l'ensemble des utilisateurs, avec des actions tout au long de leur présence dans l'entité. Le test lit qu'une simulation automatisée récurrente ou une campagne pour tous les utilisateurs a été mise en place : lire ces activités comme des actions du programme est notre lecture. Elles ne montrent ni le programme lui-même, ni que chaque utilisateur est sensibilisé.

**Ce que signifie un échec.** Aucune simulation automatisée en cours n’a réussi dans la durée déclarée avec sa prochaine exécution au plus cette durée après, et aucune campagne de formation en cours ou terminée, lancée pendant cette durée, ne vise tous les utilisateurs sans exclusion. Lisez le détail sous **What Maester found**.

#### Correction

Dans le portail Microsoft Defender, sous Formation à la simulation d'attaque, créez une simulation automatisée planifiée de façon récurrente, ou une campagne de formation pour tous les utilisateurs, dans cette durée ; avant l'exécution, donnez au compte ou à l'application avec lequel Maester se connecte la permission AttackSimulation.Read.All.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 4, mesure 4.2-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Formation à la simulation d'attaque (Microsoft Defender for Office 365)](https://learn.microsoft.com/defender-office-365/attack-simulation-training-get-started)

<!--- Results --->
%TestResult%
