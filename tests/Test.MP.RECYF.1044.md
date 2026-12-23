La mesure 13.5-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Les mécanismes de sauvegarde sont dimensionnés pour répondre aux besoins de disponibilité associés aux différents services et aux différentes activités fournis par l’entité. »

Elle vise les entités importantes et les entités essentielles.

Azure Resource Graph identifie les stratégies en service à partir des éléments protégés, hors ProtectionStopped, ProtectionPaused et BackupsSuspended. Le test compare la plus courte rétention quotidienne, hebdomadaire, mensuelle ou annuelle à Recyf.JoursRetentionSauvegardes. Une année ou un groupe de 12 mois compte 365 jours, chaque mois restant 30 jours et chaque semaine 7 jours. Une planification plus courte fait échouer le test. Sinon, un élément sans identifiant de stratégie, une stratégie absente ou une durée illisible (marquée ?) demandent une investigation. Les stratégies sans élément ne comptent pas. Pour les charges des VM comme SQL Server, seules les sauvegardes complètes comptent. Les dates réelles des points de restauration, les instantanés de restauration instantanée et l'archive restent hors du périmètre. Pour une stratégie Azure Files avec copie en coffre, le test évalue la rétention en coffre. Il ne juge pas la durée des instantanés de cette stratégie.

Sans élément actif, le test reste ignoré.

Azure Backup est facturé par instance protégée et par stockage ; lire les stratégies demande le rôle Reader sur les abonnements. Le ReCyF ne fixe pas de durée : le pack n'a donc pas de valeur par défaut, et le test est ignoré quand le réglage ne reçoit pas de valeur. Déclarez-le, de 1 à 36500 jours, dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.JoursRetentionSauvegardes": <jours> }
```

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 13.5-EI/EE pour les stratégies en service des coffres Recovery Services. Chaque planification évaluée respecte Recyf.JoursRetentionSauvegardes. Seules les sauvegardes complètes comptent pour les charges dans les VM. Les coffres Backup et les autres outils restent hors du périmètre. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Avec le rôle Reader sur un seul groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent Error.

**Interprétation.** La mesure demande des mécanismes de sauvegarde dimensionnés pour les besoins de disponibilité des services et des activités de l'entité. Le test compare la rétention de chaque planification d'Azure Backup au nombre de jours que déclare l'entité : lire cette profondeur de rétention comme une part du dimensionnement est notre lecture, et les besoins qui fixent ce nombre restent ceux de l'entité.

**Ce que signifie un échec.** Au moins une planification d'une stratégie Azure Backup qui protège un élément garde ses points de restauration moins longtemps que l'entité le déclare. Lisez le détail sous **What Maester found**.

#### Correction

Dans chaque coffre Recovery Services, modifiez les stratégies de sauvegarde en service pour que chacune de leurs planifications garde les points de restauration au moins le nombre de jours déclaré, ou corrigez Recyf.JoursRetentionSauvegardes.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 13, mesure 13.5-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Stratégies de sauvegarde des machines virtuelles Azure (Azure Backup)](https://learn.microsoft.com/azure/backup/backup-azure-arm-vms-prepare)
- [Autorisations dans Azure Resource Graph](https://learn.microsoft.com/azure/governance/resource-graph/overview#permissions-in-azure-resource-graph)

<!--- Results --->
%TestResult%
