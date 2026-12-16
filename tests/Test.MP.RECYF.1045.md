La mesure 18.1-EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité n’installe et ne conserve sur ses systèmes d’information que les ressources logicielles nécessaires à la réalisation de ses activités et services ou au maintien en condition opérationnelle ou de sécurité de ses systèmes d’information (par exemple : utilisation d’un modèle de configuration centralisé (master) contenant exclusivement les logiciels/services strictement nécessaires aux besoins métiers et d’administration). »

Elle ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [AD-DC-02](https://maester.dev/docs/tests/AD-DC-02) et rapporte son verdict. Ce contrôle lit la configuration du serveur SMB de chaque contrôleur de domaine par la communication à distance PowerShell (`MSFT_SmbServerConfiguration`) et réussit quand `EnableSMB1Protocol` vaut `False` sur tous ceux qui répondent.

Le test ouvre une session WinRM sur les contrôleurs de domaine, avec le compte que lie Maester au domaine, qu'un compte membre de Domain Users seulement n'ouvre pas par défaut. Lors des essais du pack NIS2, dans la nuit du 13 au 14 décembre 2026, la session a été refusée à un tel compte, puis s'est ouverte avec un compte d'administration du domaine ; les 15 et 16 décembre, elle ne s'est pas ouverte avec le compte sans privilège, et l'erreur du 16, « La Gestion à distance de Windows ne peut pas terminer l'opération », invitait à vérifier le nom du contrôleur, le réseau et le pare-feu, sans parler des droits du compte. Depuis un ordinateur hors du domaine, le contrôleur doit figurer dans la liste TrustedHosts de WinRM de cet ordinateur, ou être joignable par WinRM en HTTPS. Sans connexion à Active Directory, Maester le signale comme non exécuté (`OptInServiceNotConnected`) ; avec une connexion, le test est ignoré quand le contrôle ne rend pas de verdict, comme quand la session WinRM ne s'ouvre pas.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Le protocole SMBv1, que Microsoft déprécie, est désactivé sur les contrôleurs de domaine qui ont répondu. Ne sont pas lus : les serveurs membres, les postes de travail et le client SMBv1, ni ce que l'entité tient pour nécessaire ; un contrôleur qui ne répond pas n'est pas compté. C'est une preuve technique pour 18.1-EE, pour un composant des contrôleurs de domaine. Seul ce domaine Active Directory est lu : les autres domaines et forêts, Microsoft Entra ID et les autres annuaires ne le sont pas.

**Interprétation.** La mesure laisse l'entité décider des ressources logicielles nécessaires à ses activités, et 18.2-EE place la désactivation et la désinstallation sur le même plan : il ne prévoit d'autres mesures que quand ni l'une ni l'autre n'est possible. Le contrôle lit un protocole que Microsoft déprécie et recommande de désactiver : le lire comme une ressource non nécessaire, à la place de l'entité, est notre lecture.

**Ce que signifie un échec.** SMBv1 est activé sur au moins un contrôleur de domaine. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [AD-DC-02](https://maester.dev/docs/tests/AD-DC-02).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 18, mesure 18.1-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
