La mesure 12.3-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité s’assure de la définition et de la mise en œuvre des mécanismes permettant d’analyser et de qualifier les événements remontés et d’identifier les incidents potentiels ou avérés. »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute quatre contrôles intégrés et les exige tous :

- [CISA.MS.AAD.7.7](https://maester.dev/docs/tests/CISA.MS.AAD.7.7) réussit quand les réglages de chaque rôle très privilégié prévoient de notifier à des destinataires supplémentaires les affectations éligibles et actives ;
- [CISA.MS.AAD.7.8](https://maester.dev/docs/tests/CISA.MS.AAD.7.8) réussit quand les réglages du rôle Global Administrator prévoient de notifier son activation à des destinataires supplémentaires ;
- [CISA.MS.AAD.7.9](https://maester.dev/docs/tests/CISA.MS.AAD.7.9) réussit quand les réglages des autres rôles très privilégiés en font autant ;
- [CISA.MS.AAD.2.2](https://maester.dev/docs/tests/CISA.MS.AAD.2.2) lit les réglages de notification de Microsoft Entra ID Protection par une requête que Microsoft ne documente pas (`identityProtection/settings/notifications`, version bêta) et réussit quand au moins un destinataire est défini pour les utilisateurs à risque élevé.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. Privileged Identity Management demande Microsoft Entra ID P2 ou Microsoft Entra ID Governance ; Microsoft Entra ID Protection demande Microsoft Entra ID P2. Quand l'exécution ne peut pas lire les réglages d'Identity Protection, `CISA.MS.AAD.2.2` ne rend pas de verdict, et le test est ignoré, avec la raison, sauf si un autre contrôle échoue.

Le test est ignoré si la liste des rôles très privilégiés de la CISA est vide. Il lit les réglages des notifications. Il ne vérifie ni l’envoi ni la réception.

**Ce qu'une réussite étaye.** Les notifications de deux sortes d'événements sont configurées vers des destinataires définis dans le tenant : les changements des rôles très privilégiés, et les utilisateurs à risque élevé, qu'Identity Protection identifie. Les contrôles de Privileged Identity Management exigent des destinataires nommés dans les règles de notification : ceux que Privileged Identity Management notifie par défaut ne comptent pas, et ne sont pas lus. Les contrôles lisent les réglages, pas l'envoi d'une notification, ni qui la qualifie, ni la réponse, ni les autres sources d'événements. C'est une preuve technique pour 12.3-EI/EE, pour ces deux sortes d'événements. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure demande des mécanismes qui analysent et qualifient les événements remontés, et qui identifient les incidents potentiels. Les contrôles lisent que des notifications sont configurées vers des destinataires définis : lire ces notifications comme des mécanismes de la mesure est notre lecture. Identity Protection, lui, identifie un risque, donc un incident potentiel, avant de le notifier.

**Ce que signifie un échec.** Au moins un de ces événements n'a pas de destinataire défini. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez les corrections de [CISA.MS.AAD.7.7](https://maester.dev/docs/tests/CISA.MS.AAD.7.7), [CISA.MS.AAD.7.8](https://maester.dev/docs/tests/CISA.MS.AAD.7.8), [CISA.MS.AAD.7.9](https://maester.dev/docs/tests/CISA.MS.AAD.7.9) et [CISA.MS.AAD.2.2](https://maester.dev/docs/tests/CISA.MS.AAD.2.2).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 12, mesure 12.3-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
