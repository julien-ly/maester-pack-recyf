Les mesures 10.C.4-EI/EE et 11.A.3-EI/EE du ReCyF v2.5 de l'ANSSI disent :

> « L’entité effectue périodiquement, au moins annuellement, une revue des droits d’accès. Cette revue doit notamment vérifier le respect des présentes mesures relatives au droit d’accès et, le cas échéant, corriger les anomalies. »

> « Les comptes d’administration respectent les mesures relatives à la gestion des identités et des accès des utilisateurs aux systèmes d’information. »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition. Il lit par Microsoft Graph les révisions d'accès de Microsoft Entra ID Governance et garde celles qui portent sur les attributions de rôles de Microsoft Entra (`roleManagement/directory/`), comme les crée Privileged Identity Management, puis, parmi elles, celles qui couvrent tous les rôles ou au moins un rôle privilégié : le même ensemble que `MP.RECYF.1035` (`Get-MtRole -CisaHighlyPrivilegedRoles`). Pour chaque instance terminée, à l'état Completed, Applying ou Applied, il lit les décisions, et il réussit quand une telle révision porte au moins une décision Approuver ou Refuser, sur un rôle privilégié, prise dans l'année écoulée (`reviewedDateTime`). Chaque décision est rapprochée du rôle qu'elle révise : sa ressource, de type `directoryRole`, porte l'ID de la définition de rôle : le 16 décembre 2026, dans le tenant réel utilisé comme lab, la décision d'une révision de rôles portait cet ID. Une décision dont le rôle est lu compte quand ce rôle est privilégié ; une décision dont le rôle n'est pas lu compte quand la requête de la révision, entièrement lue, ne nomme que des rôles privilégiés ; sinon, une décision récente dont le rôle ne peut pas être lu demande une investigation. La requête est entièrement lue quand chaque mention d'une définition de rôle y a une forme que le test lit. Non révisé et Je ne sais pas ne comptent pas. Microsoft documente qu'une révision peut appliquer une décision par défaut (approuver, refuser ou suivre les recommandations) quand les réviseurs ne répondent pas, et qu'elle compte comme une décision : le test ne distingue pas une décision par défaut d'une décision d'un réviseur. Le test est ignoré quand la liste des rôles très privilégiés est vide. Le tableau montre d'abord les révisions à examiner, et une décision sans rôle lu plus récente qu'une décision sur un rôle privilégié. En délégué, Microsoft demande Lecteur de sécurité pour les révisions, et Lecteurs d'annuaire, Lecteur général ou Administrateur de rôle privilégié pour les définitions de rôle. Une révision ne couvre tous les rôles que quand sa requête ne nomme aucune définition de rôle ; une définition nommée sous une forme que le test ne lit pas demande une investigation.

La mesure 10.C.4-EI/EE demande une revue « au moins annuellement » : le test lit l'année écoulée, et n'a pas de réglage. Les révisions d'accès des rôles de Microsoft Entra demandent Microsoft Entra ID P2 ou Microsoft Entra ID Governance.

Les révisions limitées aux principaux de service ne comptent pas. Une décision récente dans une instance `AutoReviewing` ou `AutoReviewed` demande une investigation si aucune autre instance ne suffit à conclure. Une révision des seules éligibilités peut compter. Le tableau précise cette limite quand la requête cible les éligibilités seules.

**Ce qu'une réussite étaye.** Les attributions de rôles privilégiés de Microsoft Entra ont été revues dans l'année écoulée, et la révision garde ses décisions. Ne sont pas lus : si chaque rôle privilégié a été revu, si un réviseur a examiné les attributions ou si une décision par défaut s'est appliquée, les autres comptes d'administration, et la correction des anomalies. C'est une preuve technique pour 10.C.4-EI/EE et 11.A.3-EI/EE, pour les rôles privilégiés de Microsoft Entra. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure 11.A.3-EI/EE applique aux comptes d'administration les mesures relatives à la gestion des identités et des accès, dont la revue de 10.C.4-EI/EE. Lire une révision des rôles privilégiés de Microsoft Entra comme cette revue, appliquée aux comptes d'administration, est notre lecture.

**Ce que signifie un échec.** Aucune révision d'accès ne couvre tous les rôles de Microsoft Entra ou un rôle privilégié, ou aucune ne s'est terminée par une décision Approuver ou Refuser sur un rôle privilégié dans l'année écoulée. Lisez le détail sous **What Maester found**.

#### Correction

Dans Privileged Identity Management, créez une révision d'accès des rôles de Microsoft Entra, en commençant par les rôles privilégiés, récurrente au moins une fois par an, et demandez aux réviseurs d'enregistrer leurs décisions.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectifs 10 et 11, mesures 10.C.4-EI/EE et 11.A.3-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Révisions d'accès des rôles de Microsoft Entra dans PIM](https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-create-roles-and-resource-roles-review)

<!--- Results --->
%TestResult%
