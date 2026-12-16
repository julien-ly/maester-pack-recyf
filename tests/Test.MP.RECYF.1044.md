La mesure 13.5-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Les mécanismes de sauvegarde sont dimensionnés pour répondre aux besoins de disponibilité associés aux différents services et aux différentes activités fournis par l’entité. »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. L'entité déclare dans `Recyf.JoursRetentionSauvegardes` la rétention minimale, en jours, de chaque point de restauration que gardent ses stratégies de sauvegarde. Le test lit par Azure Resource Graph les stratégies de sauvegarde des coffres Recovery Services, et ne juge que celles qui protègent au moins un élément, lues sur les éléments protégés dont la protection n'est ni arrêtée, ni en pause, ni suspendue, comme dans `MP.RECYF.1041`. Pour chacune, il prend la rétention la plus courte des planifications quotidienne, hebdomadaire, mensuelle et annuelle que définit la stratégie, en jours (une semaine compte 7 jours, un mois 30, une année 365) : chaque point de restauration doit être gardé au moins la durée déclarée, et une planification annuelle longue ne compense pas une planification quotidienne courte. Il affiche la rétention de chaque planification, et « ? » pour une planification présente mais illisible (unité inconnue, nombre absent ou nul). Pour une stratégie de charge de travail dans une machine virtuelle, comme SQL Server ou SAP HANA, il ne juge que les planifications des sauvegardes complètes, qui fixent jusqu'où une restauration remonte : les sauvegardes différentielles, incrémentielles et de journaux sont notées, pas jugées.

Le test échoue quand une planification lisible d'une stratégie en service garde ses points moins longtemps que la durée déclarée ; il demande une investigation quand une planification est illisible, quand la rétention d'une stratégie en service ne peut pas être lue, quand des éléments protégés ne nomment aucune stratégie, que le tableau compte sur une ligne à part, ou quand un élément nomme une stratégie que la lecture n'a pas rendue, et il réussit sinon. Un refus d'Azure Resource Graph fait ignorer le test en nommant le rôle ; une limitation (429), une erreur du service (5xx) ou une erreur sans code le termine en erreur, sans verdict. Les stratégies qui ne protègent rien sont listées sans être jugées. Le plus ancien point de restauration que garde vraiment un coffre n'est pas lu : une stratégie changée récemment, ou un élément protégé récemment, peut ne pas encore avoir de points aussi anciens. La rétention des instantanés de restauration instantanée et le niveau d'archive ne sont pas lus.

Azure Backup est facturé par instance protégée et par stockage ; lire les stratégies demande le rôle Reader sur les abonnements. Le ReCyF ne fixe pas de durée : le pack n'a donc pas de valeur par défaut, et le test est ignoré quand le réglage ne reçoit pas de valeur. Déclarez-le, de 1 à 36500 jours, dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.JoursRetentionSauvegardes": <jours> }
```

**Ce qu'une réussite étaye.** Chaque planification lue de chaque stratégie Azure Backup qui protège un élément garde ses points de restauration au moins la durée que déclare l'entité, un mois comptant 30 jours et une année 365 ; pour une charge de travail dans une machine virtuelle, les planifications des sauvegardes complètes, les sauvegardes différentielles, incrémentielles et de journaux étant notées, pas jugées. Ne sont pas lus : les besoins de disponibilité des services et des activités, le temps de restauration, et les éléments à sauvegarder (13.1-EI/EE, lu par `MP.RECYF.1041`). C'est une preuve technique pour 13.5-EI/EE, pour la rétention d'Azure Backup. Les abonnements que cette connexion Azure ne peut pas lire, les coffres de sauvegarde d'Azure Backup et les sauvegardes faites avec d'autres outils ne sont pas lus.

**Interprétation.** La mesure demande des mécanismes de sauvegarde dimensionnés pour les besoins de disponibilité des services et des activités de l'entité. Le test compare la rétention de chaque planification d'Azure Backup au nombre de jours que déclare l'entité : lire cette profondeur de rétention comme une part du dimensionnement est notre lecture, et les besoins qui fixent ce nombre restent ceux de l'entité.

**Ce que signifie un échec.** Au moins une planification d'une stratégie Azure Backup qui protège un élément garde ses points de restauration moins longtemps que l'entité le déclare. Lisez le détail sous **What Maester found**.

#### Correction

Dans chaque coffre Recovery Services, modifiez les stratégies de sauvegarde en service pour que chacune de leurs planifications garde les points de restauration au moins le nombre de jours déclaré, ou corrigez Recyf.JoursRetentionSauvegardes.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 13, mesure 13.5-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Stratégies de sauvegarde des machines virtuelles Azure (Azure Backup)](https://learn.microsoft.com/azure/backup/backup-azure-arm-vms-prepare)

<!--- Results --->
%TestResult%
