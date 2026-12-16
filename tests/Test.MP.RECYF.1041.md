La mesure 13.1-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité définit et met en œuvre des procédures de sauvegarde et de restauration de ses systèmes d’information et des données qu’ils manipulent. »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. L'entité déclare dans `Recyf.PerimetresSauvegarde` les périmètres qu'elle protège avec Azure Backup ; quand un autre outil sauvegarde ses machines virtuelles, elle ne les déclare pas, et le test est ignoré. Pour les machines virtuelles Azure, le test liste par Azure Resource Graph les machines et les éléments Azure Backup des coffres Recovery Services, puis classe chaque machine d'après ses éléments actifs ; un élément dont la protection est arrêtée, en pause ou suspendue (`ProtectionStopped`, `ProtectionPaused`, `BackupsSuspended`) ne l'emporte jamais sur un élément actif. La machine est protégée quand un élément actif est à l'état `Protected` avec une dernière sauvegarde terminée ; sinon en erreur de protection quand un élément actif est à l'état `ProtectionError` ; sinon en échec quand la dernière sauvegarde d'un élément actif a échoué (`Failed` ou `Unhealthy`) ; sinon en cours de configuration quand un élément actif est à l'état `IRPending` ou n'a pas encore de sauvegarde terminée ; sinon d'état inconnu, comme `Invalid`. Sans élément actif, sa protection est arrêtée quand elle a un élément arrêté, et elle n'a pas d'élément de sauvegarde sinon. Lors des essais du pack NIS2, le 13 décembre 2026, l'état lu au lab après une sauvegarde réussie était `Completed`, pas `Healthy` comme le documente Microsoft pour `lastBackupStatus` : le test accepte `Completed`, `CompletedWithWarnings` et `Healthy`.

Le verdict : une machine sans élément de sauvegarde, dont la protection est arrêtée, en erreur de protection ou dont la dernière sauvegarde a échoué fait échouer le test ; sinon, une machine en cours de configuration ou d'état inconnu demande une investigation ; sinon, le test réussit. Le tableau donne le nombre de machines dans chaque état. Il est ignoré, avec la raison, quand il n'y a aucune machine virtuelle. Un refus d'Azure Resource Graph fait ignorer le test en nommant le rôle Reader ; une limitation (429), une erreur du service (5xx) ou une erreur sans code le termine en erreur, sans verdict. Les boîtes aux lettres, OneDrive et les sites sauvegardés avec Microsoft 365 Backup ne sont pas encore testés : Microsoft documente ses API de stockage de sauvegarde pour les applications de sauvegarde inscrites, et lors des essais du pack NIS2, le 13 décembre 2026, Microsoft Graph a refusé au lab les unités de protection avec un 403, en délégué comme en application, le service actif. Lire les machines et les éléments de sauvegarde demande le rôle Reader sur les abonnements.

```
"GlobalSettings": { "Recyf.PerimetresSauvegarde": ["AzureVirtualMachines"] }
```

**Ce qu'une réussite étaye.** Chaque machine virtuelle Azure que renvoie Azure Resource Graph a un élément Azure Backup actif, à l'état `Protected`, dont la dernière sauvegarde est `Completed`, `CompletedWithWarnings` ou `Healthy` ; un ancien élément arrêté ne la fait pas échouer. Ne sont pas lus : la procédure écrite, la restauration, que la mesure demande aussi, les données de configuration, et les données de Microsoft 365. C'est une preuve technique pour 13.1-EI/EE, pour les machines virtuelles Azure. Les abonnements que cette connexion Azure ne peut pas lire, les coffres de sauvegarde d'Azure Backup et les sauvegardes faites avec d'autres outils ne sont pas lus.

**Interprétation.** La mesure demande que l'entité définisse et mette en œuvre des procédures de sauvegarde et de restauration. Le test lit que chaque machine virtuelle Azure est protégée par une sauvegarde réussie : lire cette couverture comme la mise en œuvre de la procédure de sauvegarde, pour le périmètre déclaré, est notre lecture.

**Ce que signifie un échec.** Au moins une machine virtuelle Azure n'a aucun élément Azure Backup actif et sain : elle n'a aucun élément, sa protection n'est qu'arrêtée, un élément actif est en erreur de protection, ou sa dernière sauvegarde a échoué. Lisez le détail sous **What Maester found**.

#### Correction

Protégez chaque machine virtuelle avec Azure Backup, ou retirez AzureVirtualMachines de Recyf.PerimetresSauvegarde si un autre outil les sauvegarde.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 13, mesure 13.1-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Sauvegarder une machine virtuelle Azure (Azure Backup)](https://learn.microsoft.com/azure/backup/backup-azure-vms-introduction)

<!--- Results --->
%TestResult%
