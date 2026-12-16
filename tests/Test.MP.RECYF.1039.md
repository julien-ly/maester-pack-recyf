La mesure 12.3-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité s’assure de la définition et de la mise en œuvre des mécanismes permettant d’analyser et de qualifier les événements remontés et d’identifier les incidents potentiels ou avérés. »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute deux contrôles intégrés et les exige tous les deux :

- [CISA.MS.EXO.16.1](https://maester.dev/docs/tests/CISA.MS.EXO.16.1) lit les stratégies d'alerte et réussit quand les six stratégies que nomme la référence de la CISA (sept avec Microsoft Defender for Office 365 Plan 2) ont leur réglage de notification activé (`NotificationEnabled`) ;
- [ORCA.242](https://maester.dev/docs/tests/ORCA.242) réussit quand les alertes de protection qui lancent l'investigation et la réponse automatisées sont actives.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. Les deux contrôles déclarent Microsoft Defender for Office 365 Plan 1, que Maester vérifie avant de les exécuter. L'investigation et la réponse automatisées, que lancent les alertes de `ORCA.242`, demandent le Plan 2.

**Ce qu'une réussite étaye.** Des stratégies d'alerte sont réglées pour notifier, et les alertes qui lancent l'investigation automatisée sont actives : des mécanismes identifient des incidents potentiels de la messagerie et en lancent l'analyse. Les contrôles lisent le réglage de notification, pas les alertes produites ou envoyées ; l'investigation automatisée elle-même demande le Plan 2, et une réussite ne montre pas que le tenant l'a. Ne sont pas lus non plus : qui les reçoit, comment elles sont qualifiées et traitées, et les autres charges de travail. C'est une preuve technique pour 12.3-EI/EE, pour les menaces de la messagerie seulement. Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus.

**Ce que signifie un échec.** Au moins une de ces stratégies d'alerte n'est pas réglée pour notifier, ou une alerte de l'investigation automatisée est désactivée. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez les corrections de [CISA.MS.EXO.16.1](https://maester.dev/docs/tests/CISA.MS.EXO.16.1) et de [ORCA.242](https://maester.dev/docs/tests/ORCA.242).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 12, mesure 12.3-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
