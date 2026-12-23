La mesure 5.B.4-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité met en œuvre, au regard de la nature de la vulnérabilité :
>
> - sans délai : les actions visant à l’installation des correctifs de sécurité (par exemple : le déploiement en environnement de test, pré-production et production, mécanismes de rollback) ;
>
> - sans retard injustifié : l’application effective des correctifs de sécurité après la réalisation des actions précédentes sur les ressources exposées à des systèmes d’information tiers (par exemple : un serveur Web, un pare-feu exposé sur Internet, un serveur de messagerie) et les postes de travail des utilisateurs. »

Elle vise les entités importantes et les entités essentielles.

Le pack lit les anneaux Intune et les filtres d’affectation par Microsoft Graph beta. Il compare le plus long report des mises à jour qualité des anneaux affectés à `Recyf.GroupePiloteMisesAJour` avec le plus court des autres anneaux affectés que cette connexion peut lire. Un anneau affecté au pilote et à un autre groupe compte uniquement côté pilote. Les anneaux pilotes doivent reporter moins longtemps. Le test compare les utilisateurs et appareils des groupes inclus et exclus, groupes imbriqués compris. Il demande jusqu’à 999 membres par page sans filtrer leur type et lit les pages suivantes. Seuls les utilisateurs et les appareils comptent.

Une suspension du pilote, un filtre d’affectation, un groupe inclus sans appareil ni utilisateur visible, un groupe introuvable dans une affectation, un membre sans ID ou sans type ou un chevauchement possible demandent une investigation. Si un groupe exclu ne renvoie aucun membre, le test lit sa visibilité. Une appartenance masquée demande une investigation. Un groupe d’exclusion vide dont les membres ne sont pas masqués est admis. Les reports des mises à jour de fonctionnalités et les suspensions hors pilote sont affichés à titre indicatif.

Le test demande Microsoft Intune Plan 1, et il est ignoré tant que le réglage ne nomme pas le groupe pilote :

```
"GlobalSettings": { "Recyf.GroupePiloteMisesAJour": "<ID d'objet du groupe>" }
```

**Ce qu'une réussite étaye.** Le report configuré prévoit les mises à jour qualité pour le pilote avant les autres anneaux. Le test ne couvre ni les appareils sans anneau, ni les mises à jour accélérées qui ignorent les reports, ni le catalogue de paramètres, Autopatch, la livraison ou les tests effectifs.

**Interprétation.** La mesure demande, sans délai, les actions qui mènent à l'installation des correctifs, dont leur déploiement en environnement de test. Le report configuré est plus court pour le groupe pilote. Le test ne vérifie ni la livraison ni les essais sur les appareils.

**Ce que signifie un échec.** Le test échoue si un anneau pilote ou un autre anneau affecté manque, un anneau pilote exclut le groupe pilote ou un de ses membres, ou le report maximal des pilotes atteint ou dépasse le report minimal des autres anneaux.

#### Correction

Dans le centre d'administration Intune, sous Appareils, Mises à jour Windows, affectez au groupe pilote un anneau de mise à jour dont le report des mises à jour qualité est plus court que celui des anneaux des autres appareils, et excluez le groupe pilote des anneaux plus larges.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 5, mesure 5.B.4-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Anneaux de mise à jour Windows dans Microsoft Intune](https://learn.microsoft.com/intune/intune-service/protect/windows-10-update-rings)
- [Mises à jour accélérées](https://learn.microsoft.com/intune/device-updates/windows/configure-expedite-policy)

<!--- Results --->
%TestResult%
