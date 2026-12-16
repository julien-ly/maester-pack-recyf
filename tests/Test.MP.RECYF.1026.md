La mesure 9.7-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité procède à l’analyse des données provenant de sources externes lors de leur réception, pour y rechercher des codes malveillants, à l’exception de données de mise à jour fournies par les éditeurs et dont l’authenticité et l’intégrité sont vérifiées (par exemple : une passerelle mail analysant les pièces jointes avant distribution, un SAS de décontamination antivirale pour les clefs USB). »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute trois contrôles intégrés et les exige tous :

- [CIS.M365.2.1.2](https://maester.dev/docs/tests/CIS.M365.2.1.2) réussit quand le filtre des types de pièces jointes courants de la stratégie anti-programme malveillant par défaut est activé et couvre les types de fichiers de la liste du CIS ;
- [CISA.MS.EXO.10.2](https://maester.dev/docs/tests/CISA.MS.EXO.10.2) réussit quand chaque stratégie anti-programme malveillant activée utilise la stratégie de quarantaine `AdminOnlyAccessPolicy`, donc quand seuls les administrateurs peuvent libérer les messages mis en quarantaine comme logiciels malveillants ; sans stratégie activée, il réussit, n'ayant rien à lire ;
- [CIS.M365.2.1.5](https://maester.dev/docs/tests/CIS.M365.2.1.5) réussit quand Pièces jointes sécurisées pour SharePoint, OneDrive et Microsoft Teams est activé (`EnableATPForSPOTeamsODB`), que Documents sécurisés l'est aussi (`EnableSafeDocs`), et que les utilisateurs ne peuvent pas ouvrir un fichier que Documents sécurisés a signalé (`AllowSafeDocsOpen` à `False`).

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. Pièces jointes sécurisées demande Microsoft Defender for Office 365 Plan 1. Documents sécurisés demande une licence que Defender for Office 365 seul ne donne pas, comme Microsoft 365 E5 ou A5 : sans elle, `CIS.M365.2.1.5` échoue, ce que traite maester365/maester#2839.

**Ce qu'une réussite étaye.** Des protections contre les logiciels malveillants sont réglées pour le courrier et pour les fichiers de SharePoint, de OneDrive et de Teams : les types de pièces jointes à risque sont filtrés, seuls les administrateurs libèrent ce qui est mis en quarantaine comme logiciel malveillant, et Pièces jointes sécurisées pour SharePoint, OneDrive et Microsoft Teams et Documents sécurisés sont activés. Pour le filtre des pièces jointes, seule la stratégie anti-programme malveillant par défaut est lue. Les contrôles ne lisent pas l'analyse elle-même : Microsoft documente que la stratégie anti-programme malveillant par défaut s'applique à tous les destinataires et ne peut pas être désactivée, et que Defender for Office 365 n'analyse pas chaque fichier de SharePoint, de OneDrive et de Teams, mais analyse les fichiers de façon asynchrone, après leur dépôt. Les appareils sont lus par `MP.RECYF.1025`. C'est une preuve technique pour 9.7-EI/EE, pour la messagerie et les fichiers de collaboration de Microsoft 365 : les autres sources externes, comme les supports amovibles, ne sont pas lues. Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus.

**Interprétation.** La mesure demande d'analyser les données venues de sources externes lors de leur réception. Les contrôles lisent des réglages de protection, pas cette analyse : lire ces réglages comme une part de l'analyse du courrier et des fichiers de collaboration, que Microsoft fait pour les fichiers après leur dépôt et sans les analyser tous, est notre lecture.

**Ce que signifie un échec.** Au moins une de ces protections manque. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez les corrections de [CIS.M365.2.1.2](https://maester.dev/docs/tests/CIS.M365.2.1.2), [CISA.MS.EXO.10.2](https://maester.dev/docs/tests/CISA.MS.EXO.10.2) et [CIS.M365.2.1.5](https://maester.dev/docs/tests/CIS.M365.2.1.5).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 9, mesure 9.7-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
