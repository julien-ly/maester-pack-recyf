La mesure 5.B.4-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité met en œuvre, au regard de la nature de la vulnérabilité :
>
> - sans délai : les actions visant à l’installation des correctifs de sécurité (par exemple : le déploiement en environnement de test, pré-production et production, mécanismes de rollback) ;
>
> - sans retard injustifié : l’application effective des correctifs de sécurité après la réalisation des actions précédentes sur les ressources exposées à des systèmes d’information tiers (par exemple : un serveur Web, un pare-feu exposé sur Internet, un serveur de messagerie) et les postes de travail des utilisateurs. »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition. Il interroge Microsoft Defender Vulnerability Management par la recherche avancée de Microsoft Graph, avec ses propres requêtes. Il compte d'abord les appareils que Defender Vulnerability Management a évalués, à partir de `DeviceTvmSoftwareInventory` ; quand la recherche avancée ne peut pas résoudre cette table, il compte à la place les appareils qui ont au moins une vulnérabilité, et le dit. Il liste ensuite les vulnérabilités que Microsoft classe critiques et qui sont ouvertes sur un appareil (`DeviceTvmSoftwareVulnerabilities`), avec leur date de publication tirée de `DeviceTvmSoftwareVulnerabilitiesKB`.

Le test échoue quand l'une d'elles a été publiée il y a plus de `Recyf.JoursVulnerabilitesCritiques` jours, demande une investigation quand seules des vulnérabilités sans date de publication font obstacle, et réussit sinon. La requête rend toujours une ligne de synthèse : sans elle, comme quand Microsoft Graph limite la requête, le test est ignoré. Il compte depuis la publication de la vulnérabilité, seule date que donne la recherche avancée, et non depuis son apparition sur l'appareil. Le test demande Microsoft Defender for Endpoint, avec les données de Defender Vulnerability Management dans la recherche avancée ; Maester vérifie la licence d'une charge de travail de Microsoft Defender XDR avant de l'exécuter.

La mesure demande l'application effective des correctifs « sans retard injustifié », sans fixer de délai : le pack n'a donc pas de valeur par défaut, et le test est ignoré quand le réglage ne reçoit pas de valeur. Déclarez-le, de 1 à 365 jours, dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.JoursVulnerabilitesCritiques": <jours> }
```

Les nombres d'appareils viennent de `dcount`, que la recherche avancée calcule de façon approchée sur de grands volumes : ils peuvent différer légèrement du nombre exact.

**Ce qu'une réussite étaye.** Sur les appareils que Microsoft Defender évalue, aucune vulnérabilité que Microsoft classe critique et publiée depuis plus longtemps que le délai de l'entité n'est ouverte. Ne sont pas lus : les vulnérabilités d'autres gravités, celles que l'entité juge elle-même urgentes, les actions de test et de déploiement qui précèdent l'application (`MP.RECYF.1019` lit un anneau pilote), et les logiciels que Defender n'évalue pas. C'est une preuve technique pour 5.B.4-EI/EE, pour ces appareils et ces vulnérabilités. Les appareils qui ne sont pas intégrés à Microsoft Defender for Endpoint, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Interprétation.** La mesure demande d'appliquer les correctifs au regard de la nature de la vulnérabilité, sans retard injustifié. Le test lit la gravité que donne Microsoft et le temps écoulé depuis la publication : les lire à la place de la nature de la vulnérabilité et du retard que juge l'entité est notre lecture.

**Ce que signifie un échec.** Au moins une vulnérabilité classée critique et publiée depuis plus longtemps que le délai déclaré est ouverte sur un appareil. Le test compte depuis la publication : un échec peut aussi venir d'un appareil intégré récemment, d'un logiciel installé récemment ou d'une vulnérabilité publiée avant son correctif, et la vulnérabilité peut être présente sur l'appareil depuis moins longtemps que le délai. Lisez le détail sous **What Maester found**.

Seuls les appareils évalués par Defender comptent. En cas de refus, même sans code HTTP, vérifiez `ThreatHunting.Read.All` et les rôles du compte.

#### Correction

Corrigez les vulnérabilités listées sur les appareils, en suivant les recommandations de sécurité de Microsoft Defender Vulnerability Management, ou documentez pourquoi une vulnérabilité ne demande pas de correctif.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 5, mesure 5.B.4-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Recherche avancée : DeviceTvmSoftwareVulnerabilities (Microsoft Defender XDR)](https://learn.microsoft.com/defender-xdr/advanced-hunting-devicetvmsoftwarevulnerabilities-table)

<!--- Results --->
%TestResult%
