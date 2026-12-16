La mesure 5.A.1-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité élabore et maintient à jour au moins une cartographie de ses systèmes d’information dont le niveau de détail est suffisant pour lui permettre :
>
> - d’assurer le maintien en condition opérationnelles et de sécurité de ces systèmes (par exemple : être capable d’identifier les ressources matérielles ou logicielles vulnérables suite à la publication d’un bulletin d’alerte) ;
>
> - de pouvoir réagir sans retard injustifié à un incident de sécurité affectant ces systèmes d’information (par exemple : être capable d’identifier les ressources matérielles ou logicielles affectées par un incident de sécurité et ainsi limiter les conséquences de l’incident).
>
> Cette cartographie peut s’appuyer sur les recommandations de l’autorité nationale de sécurité des systèmes d’information en matière de cartographie. »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. Il lit par Microsoft Graph les appareils que gère Microsoft Intune, et réussit quand chacun s'est synchronisé avec Intune dans les `Recyf.JoursSynchronisationAppareils` derniers jours (`lastSyncDateTime`). Un appareil qui ne s'est jamais synchronisé, ou dont la date de synchronisation est dans le futur, n'est pas à jour. Le tableau donne l'agent de gestion de chaque appareil listé. Le test est ignoré quand Intune ne gère aucun appareil. Il demande Microsoft Intune Plan 1.

Le ReCyF ne fixe pas de durée : le pack n'a donc pas de valeur par défaut, et le test est ignoré quand le réglage ne reçoit pas de valeur. Déclarez-le, de 1 à 365 jours, dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.JoursSynchronisationAppareils": <jours> }
```

**Ce qu'une réussite étaye.** Chaque appareil que gère Intune a eu un contact avec Intune, une synchronisation, dans la durée de l'entité. Les détails de son inventaire peuvent être plus anciens : Microsoft documente que l'inventaire matériel et logiciel d'Intune s'actualise tous les sept jours à partir de l'inscription de l'appareil, indépendamment de la synchronisation. Ne sont pas lus : l'exhaustivité de l'inventaire, son exactitude, les ressources qu'Intune ne gère pas, et le reste de la cartographie, comme les logiciels, les flux et les interconnexions. C'est une preuve technique pour 5.A.1-EI/EE, pour l'inventaire des appareils d'Intune. Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Interprétation.** La mesure demande une cartographie tenue à jour, assez détaillée pour retrouver les ressources vulnérables ou touchées par un incident. Le test lit depuis quand chaque appareil s'est synchronisé avec Intune : lire l'inventaire d'Intune comme une part de cette cartographie, et la fraîcheur du contact de chaque appareil avec Intune comme une part de sa mise à jour, est notre lecture.

**Ce que signifie un échec.** Au moins un appareil ne s'est pas synchronisé dans la durée déclarée. Lisez le détail sous **What Maester found**.

#### Correction

Revoyez les appareils listés : retirez ceux qui ne servent plus, ou remettez-les en ligne pour qu'ils se synchronisent avec Intune. Une règle de nettoyage des appareils masque ceux qui cessent de se connecter.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 5, mesure 5.A.1-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Synchroniser un appareil (Microsoft Intune)](https://learn.microsoft.com/intune/intune-service/remote-actions/device-sync)

<!--- Results --->
%TestResult%
