La mesure 13.1-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité définit et met en œuvre des procédures de sauvegarde et de restauration de ses systèmes d’information et des données qu’ils manipulent. »

Elle vise les entités importantes et les entités essentielles.

Quand Recyf.PerimetresSauvegarde contient AzureVirtualMachines, Azure Resource Graph fournit les machines virtuelles et leurs éléments de sauvegarde des coffres Recovery Services. Une machine réussit avec un élément actif Protected dont la dernière sauvegarde vaut Completed, CompletedWithWarnings ou Healthy sans sélection de disques signalée. Une liste d'exclusion non vide ou toute liste d'inclusion laisse la couverture à vérifier. Un élément arrêté, en pause ou suspendu ne l'emporte jamais sur un élément actif. L'absence d'élément, une protection seulement arrêtée, une erreur de protection ou le dernier échec de sauvegarde font échouer le test. Sinon, une configuration en cours, un état inconnu ou une sauvegarde sélective demandent une investigation. Le tableau affiche lastBackupTime pour 50 éléments actifs au plus, sans juger l'ancienneté. Les autres outils, les coffres Backup et les données de Microsoft 365 restent hors du périmètre.

Le test reste ignoré sans machine virtuelle ou sans déclaration du périmètre. La lecture demande le rôle Reader sur les abonnements.

```
"GlobalSettings": { "Recyf.PerimetresSauvegarde": ["AzureVirtualMachines"] }
```

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 13.1-EI/EE pour les VM de Recyf.PerimetresSauvegarde. Chacune a un élément protégé avec une sauvegarde terminée sans exclusion de disque signalée. Aucun seuil d'ancienneté n'est déclaré. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Avec le rôle Reader sur un seul groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent Error.

**Interprétation.** La mesure demande que l'entité définisse et mette en œuvre des procédures de sauvegarde et de restauration. Le test lit que chaque machine virtuelle Azure est protégée par une sauvegarde réussie : lire cette couverture comme la mise en œuvre de la procédure de sauvegarde, pour le périmètre déclaré, est notre lecture.

**Ce que signifie un échec.** Au moins une machine virtuelle Azure n'a aucun élément Azure Backup actif et sain : elle n'a aucun élément, sa protection n'est qu'arrêtée, un élément actif est en erreur de protection, ou sa dernière sauvegarde a échoué. Lisez le détail sous **What Maester found**.

#### Correction

Protégez chaque machine virtuelle avec Azure Backup, ou retirez AzureVirtualMachines de Recyf.PerimetresSauvegarde si un autre outil les sauvegarde.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 13, mesure 13.1-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Sauvegarder une machine virtuelle Azure (Azure Backup)](https://learn.microsoft.com/azure/backup/backup-azure-vms-introduction)
- [Autorisations dans Azure Resource Graph](https://learn.microsoft.com/azure/governance/resource-graph/overview#permissions-in-azure-resource-graph)
- [Sauvegarde sélective des disques](https://learn.microsoft.com/azure/backup/selective-disk-backup-restore)

<!--- Results --->
%TestResult%
