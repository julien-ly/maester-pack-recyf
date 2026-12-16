La mesure 20.4-EE du ReCyF v2.5 de l'ANSSI dit :

> « En lien avec la démarche d’amélioration continue, l’entité collecte les données de supervision et les évènements de sécurité utiles à la détection des scénarios principaux de menaces, conformément à la disposition prévue en 20.1-EE. Les journaux et évènements reflètent, la variété des activités du système d’information associées (par exemple : réseau, système, applicatif, utilisateur). »

Elle ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [CIS.M365.3.1.1](https://maester.dev/docs/tests/CIS.M365.3.1.1) et rapporte son verdict. Ce contrôle lit le réglage d'audit de l'organisation dans Exchange Online (`UnifiedAuditLogIngestionEnabled`, par `Get-AdminAuditLogConfig`) et réussit quand il est activé : le journal d'audit unifié de Microsoft 365, consultable dans Microsoft Purview Audit, enregistre l'activité des utilisateurs et des administrateurs. Il est ignoré quand Exchange Online ne renvoie pas de valeur pour ce réglage, et se termine en erreur quand la requête échoue. Le test demande une connexion à Exchange Online.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Un prérequis de cette mise en œuvre.** La mesure demande de collecter des journaux qui reflètent notamment les activités applicatives et des utilisateurs. Ce test montre qu'une source de ces journaux existe pour Microsoft 365 et Microsoft Entra ID, ce que la mesure n'exige pas en tant que tel ; il ne montre pas que la supervision les collecte.

**Ce qu'une réussite étaye.** Le journal d'audit unifié enregistre l'activité de tout Microsoft 365. Microsoft documente qu'il contient les activités de Microsoft Entra ID sur les utilisateurs, les groupes, les applications, les domaines et l'annuaire faites dans le centre d'administration Microsoft 365 ou le portail de gestion Azure, comme l'ajout d'un utilisateur ou d'un membre à un groupe ou à un rôle, et que par défaut il garde les enregistrements 180 jours, ou un an pour l'activité Microsoft Entra ID, Exchange et SharePoint des utilisateurs qui ont une licence E5 ou un module complémentaire d'audit ; une stratégie de rétention d'audit personnalisée peut raccourcir cette durée, jusqu'à 7 jours, ou l'allonger. Microsoft Entra ID tient aussi son propre journal d'audit, que ce réglage n'active ni ne désactive : Microsoft documente qu'il en garde les entrées 7 jours sans licence Microsoft Entra ID P1 ou P2, et 30 jours avec. C'est une preuve technique pour 20.4-EE, comme prérequis de cette mise en œuvre et pour Microsoft 365 et Microsoft Entra ID seulement. Ne sont pas lus : les événements eux-mêmes, la collecte par la supervision et son délai (20.1-EE), les stratégies de rétention, donc la conservation d'au moins trois mois (20.5-EE), la protection des journaux (20.6-EE), leurs exports et leur analyse, ni les journaux des autres systèmes, comme un annuaire local. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** La recherche dans le journal d'audit est désactivée. Microsoft documente qu'elle est activée par défaut pour les organisations des offres entreprise, mais pas pour les licences des petites et moyennes entreprises, comme Microsoft 365 Business Premium, ni pour les tenants non gérés en essai gratuit de licences entreprise. Le journal d'audit de Microsoft Entra enregistre quand même les modifications de l'annuaire, pendant sa propre durée de conservation. Lisez le résultat du contrôle sous **What Maester found**.

**Ce qu'il faut garder.** Un export d'une recherche dans le journal d'audit, dans Microsoft Purview sous Audit, par exemple sur les changements de rôles et d'appartenances aux groupes sur une période, montre que l'activité a été enregistrée, ce que le contrôle ne lit pas. Audit (Standard) exporte jusqu'à 50 000 enregistrements par recherche.

#### Correction

Suivez la correction de [CIS.M365.3.1.1](https://maester.dev/docs/tests/CIS.M365.3.1.1). Microsoft documente que l'activation de l'audit peut prendre jusqu'à 60 minutes.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 20, mesures 20.1-EE à 20.6-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Turn auditing on or off (Microsoft Purview)](https://learn.microsoft.com/purview/audit-log-enable-disable)
- [Search the audit log (Microsoft Purview)](https://learn.microsoft.com/purview/audit-search)
- [Manage audit log retention policies (Microsoft Purview)](https://learn.microsoft.com/purview/audit-log-retention-policies)
- [Microsoft Entra data retention](https://learn.microsoft.com/entra/identity/monitoring-health/reference-reports-data-retention)

<!--- Results --->
%TestResult%
