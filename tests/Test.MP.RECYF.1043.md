La mesure 13.3-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Les sauvegardes sont protégées d’un incident les rendant inexploitables (par exemple : le stockage hors-ligne pour répondre à un incident de type rançongiciel). »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. L'entité déclare dans `Recyf.RedondanceSauvegardes` la redondance de stockage dont ses copies de sauvegarde ont besoin : `ZoneRedundant` (copies réparties entre les zones de disponibilité de la région) ou `GeoRedundant` (copies aussi dans la région jumelée). Pour chaque coffre Recovery Services et chaque coffre de sauvegarde, le test lit par Azure Resource Graph la redondance de son stockage ; pour un coffre de sauvegarde, celle de son magasin de données `VaultStore`. Microsoft documente ZoneRedundant et GeoRedundant comme deux propriétés différentes : GeoRedundant ajoute une copie dans une autre région, sans répartir les copies entre les zones de la région principale. Un coffre réussit donc quand sa redondance est celle déclarée, et échoue quand elle en est une autre, LocallyRedundant compris. Le test demande une investigation quand la redondance d'un coffre ne peut pas être lue. Un refus d'Azure Resource Graph fait ignorer le test en nommant le rôle Reader ; une limitation (429), une erreur du service (5xx) ou une erreur sans code le termine en erreur, sans verdict.

Le test ne demande aucune licence ; sa lecture demande le rôle Reader sur les abonnements. Il est ignoré tant que le réglage ne nomme pas de redondance. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.RedondanceSauvegardes": "GeoRedundant" }
```

**Ce qu'une réussite étaye.** Les coffres Azure Backup gardent leurs copies avec la redondance de stockage que fixe l'entité : dans plusieurs zones, ou aussi dans une seconde région. Ne sont pas lus : le stockage hors ligne que cite la mesure, l'immuabilité des coffres, la séparation des copies du réseau du système, le niveau d'archive et les autres outils de sauvegarde. C'est une preuve technique pour 13.3-EI/EE, pour les coffres Azure Backup. Les abonnements que cette connexion Azure ne peut pas lire, et les sauvegardes faites avec d'autres outils, ne sont pas lus.

**Interprétation.** La mesure demande que les sauvegardes soient protégées d'un incident qui les rendrait inexploitables, et cite en exemple le stockage hors ligne contre un rançongiciel. Le test lit la redondance du stockage des coffres : lire des copies réparties sur plusieurs zones, ou aussi dans une seconde région, comme une protection contre un incident de zone ou de région est notre lecture. Cette redondance ne protège ni d'un rançongiciel ni d'une suppression : `MP.RECYF.1042` lit la suppression réversible des coffres Recovery Services.

**Ce que signifie un échec.** Au moins un coffre garde ses copies avec une autre redondance de stockage que celle de Recyf.RedondanceSauvegardes. Lisez le détail sous **What Maester found**.

#### Correction

Réglez la redondance de stockage de chaque coffre sur la valeur déclarée avant qu'il ne protège un élément, ou déplacez les éléments vers un coffre créé avec cette redondance : Azure Backup ne change pas la redondance d'un coffre qui contient déjà des sauvegardes.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 13, mesure 13.3-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Redondance du stockage d'un coffre Recovery Services (Azure Backup)](https://learn.microsoft.com/azure/backup/backup-create-recovery-services-vault#set-storage-redundancy)

<!--- Results --->
%TestResult%
