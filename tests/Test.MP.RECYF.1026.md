La mesure 9.7-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité procède à l’analyse des données provenant de sources externes lors de leur réception, pour y rechercher des codes malveillants, à l’exception de données de mise à jour fournies par les éditeurs et dont l’authenticité et l’intégrité sont vérifiées (par exemple : une passerelle mail analysant les pièces jointes avant distribution, un SAS de décontamination antivirale pour les clefs USB). »

Elle vise les entités importantes et les entités essentielles.

Le test exige la réussite des deux contrôles intégrés et du contrôle de quarantaine du pack.

- [CIS.M365.2.1.2](https://maester.dev/docs/tests/CIS.M365.2.1.2) réussit quand le filtre des types de pièces jointes courants de la stratégie anti-programme malveillant par défaut est activé et couvre les types de fichiers de la liste du CIS.
- Le pack utilise `Get-MtExoThreatPolicyMalware` sur toutes les versions de Maester. Chaque stratégie antimalware active doit avoir `QuarantineTag` égal à `AdminOnlyAccessPolicy`. Le pack lit `IsEnabled` pour les stratégies par défaut et prédéfinies. Les autres ne comptent qu’avec une règle active liée par `MalwareFilterPolicy`. Sans stratégie active, cette vérification est ignorée. Elle porte sur le réglage de la quarantaine. Cette valeur limite aussi les demandes de libération. Les utilisateurs ne peuvent pas libérer eux-mêmes un logiciel malveillant.
- [CIS.M365.2.1.5](https://maester.dev/docs/tests/CIS.M365.2.1.5) réussit quand Pièces jointes sécurisées pour SharePoint, OneDrive et Microsoft Teams est activé (`EnableATPForSPOTeamsODB`), que Documents sécurisés l'est aussi (`EnableSafeDocs`), et que les utilisateurs ne peuvent pas ouvrir un fichier que Documents sécurisés a signalé (`AllowSafeDocsOpen` à `False`).

Le test échoue si un contrôle échoue. Sinon, une erreur prime sur une lecture ignorée, par exemple pour un accès refusé. Si la liste des licences est connue, `CIS.M365.2.1.5` exige `ATP_ENTERPRISE` dans Maester 3.0.0 et `SAFEDOCS` depuis la correction #2839. Le contrôle est ignoré si le prérequis manque. Si les licences sont inconnues, Maester tente la vérification.

**Ce qu'une réussite étaye.** Des protections contre les logiciels malveillants sont réglées pour le courrier et pour les fichiers de SharePoint, de OneDrive et de Teams : les types de pièces jointes à risque sont filtrés, les stratégies antimalware actives utilisent AdminOnlyAccessPolicy, et Pièces jointes sécurisées pour SharePoint, OneDrive et Microsoft Teams et Documents sécurisés sont activés. Pour le filtre des pièces jointes, seule la stratégie anti-programme malveillant par défaut est lue. Les contrôles ne lisent pas l'analyse elle-même : Microsoft documente que la stratégie anti-programme malveillant par défaut s'applique à tous les destinataires et ne peut pas être désactivée, et que Defender for Office 365 n'analyse pas chaque fichier de SharePoint, de OneDrive et de Teams, mais analyse les fichiers de façon asynchrone, après leur dépôt. Les appareils sont lus par `MP.RECYF.1025`. C'est une preuve technique pour 9.7-EI/EE, pour la messagerie et les fichiers de collaboration de Microsoft 365 : les autres sources externes, comme les supports amovibles, ne sont pas lues. Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus.

**Interprétation.** La mesure demande d'analyser les données venues de sources externes lors de leur réception. Les contrôles lisent des réglages de protection, pas cette analyse : lire ces réglages comme une part de l'analyse du courrier et des fichiers de collaboration, que Microsoft fait pour les fichiers après leur dépôt et sans les analyser tous, est notre lecture.

**Ce que signifie un échec.** Au moins une de ces protections manque. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Dans Microsoft Defender, examinez les [stratégies antimalware](https://security.microsoft.com/antimalwarev2). Pour chacune des stratégies actives, sélectionnez `AdminOnlyAccessPolicy` pour la quarantaine des logiciels malveillants. Pour les autres réglages, suivez les corrections de [CIS.M365.2.1.2](https://maester.dev/docs/tests/CIS.M365.2.1.2) et [CIS.M365.2.1.5](https://maester.dev/docs/tests/CIS.M365.2.1.5).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 9, mesure 9.7-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
