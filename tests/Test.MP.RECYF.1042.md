La mesure 13.3-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Les sauvegardes sont protégées d’un incident les rendant inexploitables (par exemple : le stockage hors-ligne pour répondre à un incident de type rançongiciel). »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute le contrôle intégré [MT.1065](https://maester.dev/docs/tests/MT.1065) et rapporte son verdict. Ce contrôle liste les coffres Recovery Services par Azure Resource Graph, lit la configuration de sauvegarde de chacun et, à partir de Maester 3.1.0, réussit quand la suppression réversible (`softDeleteFeatureState`) vaut `Enabled` ou `AlwaysON` dans tous ; un coffre dont la configuration ne peut pas être lue ne compte pas comme protégé. Le test demande une connexion à Azure avec le rôle Reader sur les abonnements des coffres.

Avec une version de Maester antérieure à 3.1.0, le test est ignoré avec la raison : `MT.1065` y lit `enhancedSecurityState`, fait échouer un coffre dont la suppression réversible vaut `AlwaysON` et ignore un coffre qu'il ne peut pas lire. Deux pull requests changent `MT.1065` pour Maester 3.1.0 : [#2828](https://github.com/maester365/maester/pull/2828), dans 3.1.0-preview03, lui fait lire `softDeleteFeatureState` et accepter `AlwaysON` ; [#2890](https://github.com/maester365/maester/pull/2890), dans 3.1.0-preview13, ne compte plus un coffre illisible comme protégé. Le test est donc ignoré aussi avec une préversion de 3.1.0 antérieure à preview13, et sa raison dit lesquelles des deux corrections manquent. À partir de 3.1.0, le test liste d'abord les coffres : quand il n'y en a aucun, il est ignoré, car le contrôle réussirait sans rien lire ; Maester ignore lui-même ce cas à partir de 3.1.0-preview31.

**Ce qu'une réussite étaye.** Les copies de sauvegarde des coffres Recovery Services ne peuvent pas être supprimées d'un coup : une copie supprimée reste gardée pendant une durée de rétention, et elle peut être restaurée. Microsoft documente deux limites : la suppression réversible ne s'applique pas aux points de récupération des journaux de SQL Server et de SAP HANA, et les instantanés de restauration instantanée peuvent être supprimés avant la fin de la période. Ne sont pas lus : l'accès aux copies, l'immuabilité, l'autorisation multi-utilisateur, le stockage hors ligne que cite la mesure en exemple, et les sauvegardes hors d'Azure Backup. C'est une preuve technique pour 13.3-EI/EE, pour les coffres Recovery Services. Les abonnements Azure que l'identité connectée ne peut pas lire, et les systèmes hors de cet environnement Microsoft, ne sont pas lus. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Avec le rôle Reader sur un seul groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent Error.

**Ce que signifie un échec.** Au moins un coffre Recovery Services n'a pas la suppression réversible activée, ou sa configuration n'a pas pu être lue. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [MT.1065](https://maester.dev/docs/tests/MT.1065).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 13, mesure 13.3-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Autorisations dans Azure Resource Graph](https://learn.microsoft.com/azure/governance/resource-graph/overview#permissions-in-azure-resource-graph)

<!--- Results --->
%TestResult%
