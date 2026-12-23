La mesure 13.3-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Les sauvegardes sont protégées d’un incident les rendant inexploitables (par exemple : le stockage hors-ligne pour répondre à un incident de type rançongiciel). »

Elle vise les entités importantes et les entités essentielles.

Azure Resource Graph fournit les coffres Recovery Services et Backup, les éléments protégés, les instances de sauvegarde et leurs stratégies. Le test liste les coffres vides sans les juger et reste ignoré si aucun élément n'est visible. Les instantanés de disques managés restent hors du coffre. Une stratégie de rétention en coffre pour les partages de fichiers ou une règle VaultStore pour Data Protection permet d'identifier des copies en coffre. Si seules des copies opérationnelles sont visibles ou si le niveau reste inconnu, il faut vérifier. Dès qu'une copie en coffre est identifiée, la redondance doit correspondre exactement à Recyf.RedondanceSauvegardes. ZoneRedundant répartit les copies entre zones. GeoRedundant ajoute une copie dans une seconde région. Chaque réglage répond à un besoin distinct. Une redondance illisible demande une investigation.

Le test ne demande aucune licence ; sa lecture demande le rôle Reader sur les abonnements. Il est ignoré tant que le réglage ne nomme pas de redondance. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.RedondanceSauvegardes": "GeoRedundant" }
```

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 13.3-EI/EE pour les coffres avec des copies en coffre identifiées. Leur stockage correspond à Recyf.RedondanceSauvegardes. Cela ne couvre ni les copies opérationnelles ni les autres outils. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Avec le rôle Reader sur un seul groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent Error.

**Interprétation.** La mesure demande que les sauvegardes soient protégées d'un incident qui les rendrait inexploitables, et cite en exemple le stockage hors ligne contre un rançongiciel. Le test lit la redondance du stockage des coffres : lire des copies réparties sur plusieurs zones, ou aussi dans une seconde région, comme une protection contre un incident de zone ou de région est notre lecture. Cette redondance ne protège ni d'un rançongiciel ni d'une suppression : `MP.RECYF.1042` lit la suppression réversible des coffres Recovery Services.

**Ce que signifie un échec.** Au moins un coffre avec des copies en coffre identifiées utilise une autre redondance. Lisez le détail sous **What Maester found**.

#### Correction

Vérifiez le niveau de sauvegarde. Choisissez un coffre dont la redondance correspond au réglage et planifiez la migration si cette propriété ne peut plus changer.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 13, mesure 13.3-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Redondance du stockage d'un coffre Recovery Services (Azure Backup)](https://learn.microsoft.com/azure/backup/backup-create-recovery-services-vault#set-storage-redundancy)
- [Autorisations dans Azure Resource Graph](https://learn.microsoft.com/azure/governance/resource-graph/overview#permissions-in-azure-resource-graph)
- [Azure Disk Backup](https://learn.microsoft.com/azure/backup/disk-backup-overview)
- [Azure Files](https://learn.microsoft.com/azure/backup/backup-create-recovery-services-vault#set-storage-redundancy)
- [Azure Blob Storage](https://learn.microsoft.com/azure/backup/blob-backup-overview)

<!--- Results --->
%TestResult%
