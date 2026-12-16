La mesure 5.B.4-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité met en œuvre, au regard de la nature de la vulnérabilité :
>
> - sans délai : les actions visant à l’installation des correctifs de sécurité (par exemple : le déploiement en environnement de test, pré-production et production, mécanismes de rollback) ;
>
> - sans retard injustifié : l’application effective des correctifs de sécurité après la réalisation des actions précédentes sur les ressources exposées à des systèmes d’information tiers (par exemple : un serveur Web, un pare-feu exposé sur Internet, un serveur de messagerie) et les postes de travail des utilisateurs. »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. Il lit par Microsoft Graph le groupe, les anneaux de mise à jour Windows de Microsoft Intune (`windowsUpdateForBusinessConfiguration`) et leurs affectations. L'entité déclare dans `Recyf.GroupePiloteMisesAJour` le groupe dont les appareils testent en premier les mises à jour qualité de Windows. Les anneaux pilotes sont ceux qui sont affectés au groupe pilote ; les autres anneaux, ceux qui sont affectés à tous les appareils, à tous les utilisateurs ou à d'autres groupes. Le test réussit quand le plus long report des mises à jour qualité des anneaux pilotes est plus court que le plus court des autres anneaux : la configuration donne chaque mise à jour qualité au groupe pilote en premier. La livraison réelle des mises à jour n'est pas mesurée.

Le test échoue quand aucun anneau n'est affecté au groupe pilote, quand il n'y a aucun autre anneau, ou quand un anneau pilote reporte au moins autant qu'un autre anneau. Il demande une investigation quand un anneau affecté à tous les appareils ou à tous les utilisateurs n'exclut pas le groupe pilote, qui reçoit alors les deux anneaux et leur conflit, quand une affectation utilise un filtre que le test n'évalue pas, quand le groupe pilote n'a aucun membre utilisateur ni appareil, car il recevrait les mises à jour en premier sans qu'aucun appareil ne les teste ; un anneau peut viser un groupe d'utilisateurs ou d'appareils, et un groupe qui ne contient que d'autres objets ne compte pas comme peuplé, ou quand un anneau pilote a les mises à jour qualité suspendues (`qualityUpdatesPaused`), car le groupe pilote ne les reçoit pas tant que dure la suspension. Les reports des mises à jour de fonctionnalités, et la suspension des autres anneaux, sont montrés sans être jugés. Les groupes imbriqués ne sont pas comparés : un groupe pilote placé dans le groupe d'un autre anneau n'est pas vu. Le test demande Microsoft Intune Plan 1, et il est ignoré tant que le réglage ne nomme pas le groupe pilote :

```
"GlobalSettings": { "Recyf.GroupePiloteMisesAJour": "<ID d'objet du groupe>" }
```

**Ce qu'une réussite étaye.** La configuration des anneaux d'Intune donne les mises à jour qualité de Windows au groupe pilote des jours avant les autres anneaux. La livraison réelle n'est pas mesurée. Ne sont pas lus : si quelqu'un vérifie les mises à jour sur les appareils pilotes, les environnements de préproduction et de production que cite la mesure, les mises à jour des autres logiciels, les profils de mise à jour de fonctionnalités et Windows Autopatch. C'est une preuve technique pour 5.B.4-EI/EE, pour les mises à jour qualité de Windows. Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Interprétation.** La mesure demande, sans délai, les actions qui mènent à l'installation des correctifs, dont leur déploiement en environnement de test. Le test montre qu'un groupe pilote reçoit les mises à jour qualité en premier : lire cette livraison en avance comme un déploiement en test est notre lecture, et elle ne montre pas que l'entité teste quoi que ce soit sur les appareils pilotes.

**Ce que signifie un échec.** Aucun anneau de mise à jour n'est affecté au groupe pilote, aucun anneau ne couvre les autres appareils, ou un anneau pilote reporte les mises à jour qualité autant qu'un autre anneau. Lisez le détail sous **What Maester found**.

#### Correction

Dans le centre d'administration Intune, sous Appareils, Mises à jour Windows, affectez au groupe pilote un anneau de mise à jour dont le report des mises à jour qualité est plus court que celui des anneaux des autres appareils, et excluez le groupe pilote des anneaux plus larges.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 5, mesure 5.B.4-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Anneaux de mise à jour Windows dans Microsoft Intune](https://learn.microsoft.com/intune/intune-service/protect/windows-10-update-rings)

<!--- Results --->
%TestResult%
