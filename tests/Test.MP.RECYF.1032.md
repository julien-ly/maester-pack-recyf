La mesure 10.C.4-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité effectue périodiquement, au moins annuellement, une revue des droits d’accès. Cette revue doit notamment vérifier le respect des présentes mesures relatives au droit d’accès et, le cas échéant, corriger les anomalies. »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition. Il lit par Microsoft Graph les révisions d'accès de Microsoft Entra ID Governance, leurs définitions et leurs instances. Pour chaque instance terminée, à l'état Completed, Applying ou Applied (une révision arrêtée ou arrivée à son terme garde ses décisions pendant que Microsoft Entra ID les applique), il lit les décisions, et il réussit quand une instance porte au moins une décision Approuver ou Refuser prise dans l'année écoulée, comptée depuis la date de la décision (`reviewedDateTime`) et non depuis la fin prévue de la révision. Non révisé et Je ne sais pas ne comptent pas. Microsoft documente qu'une révision peut appliquer une décision par défaut (approuver, refuser ou suivre les recommandations) quand les réviseurs ne répondent pas, et qu'elle compte comme une décision : le test ne distingue pas une décision par défaut d'une décision d'un réviseur. Le test échoue quand aucune révision n'existe, ou qu'aucune n'a de décision dans l'année.

La mesure demande une revue « au moins annuellement » : le test lit l'année écoulée, et n'a pas de réglage. Les révisions d'accès demandent Microsoft Entra ID P2 ou Microsoft Entra ID Governance.

Les révisions limitées aux principaux de service ne comptent pas. Une décision récente dans une instance `AutoReviewing` ou `AutoReviewed` demande une investigation si aucune autre instance ne suffit à conclure.

**Ce qu'une réussite étaye.** Des droits d'accès de Microsoft Entra ID ont été revus dans l'année écoulée, et la révision garde ses décisions. Ne sont pas lus : la portée de chaque révision, si chaque droit a été revu, si un réviseur a examiné les accès ou si une décision par défaut s'est appliquée, le respect des autres mesures relatives aux droits d'accès que la revue doit vérifier, et la correction des anomalies qu'elle trouve. C'est une preuve technique pour 10.C.4-EI/EE, pour les droits d'accès de Microsoft Entra ID. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Aucune révision des accès des utilisateurs n'existe, ou aucune ne s'est terminée par une décision Approuver ou Refuser dans l'année écoulée. Lisez le détail sous **What Maester found**.

#### Correction

Créez dans Microsoft Entra ID Governance une révision des accès concernés, récurrente au moins une fois par an, et demandez aux réviseurs d'enregistrer leurs décisions.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.C.4-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Révisions d'accès de Microsoft Entra ID Governance](https://learn.microsoft.com/entra/id-governance/access-reviews-overview)

<!--- Results --->
%TestResult%
