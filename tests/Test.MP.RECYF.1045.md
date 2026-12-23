La mesure 18.1-EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité n’installe et ne conserve sur ses systèmes d’information que les ressources logicielles nécessaires à la réalisation de ses activités et services ou au maintien en condition opérationnelle ou de sécurité de ses systèmes d’information (par exemple : utilisation d’un modèle de configuration centralisé (master) contenant exclusivement les logiciels/services strictement nécessaires aux besoins métiers et d’administration). »

Elle ne vise que les entités essentielles.

Le test est ignoré si `Recyf.CategorieEntite` manque ou vaut `EI`. Pour une entité essentielle, déclarez la catégorie dans `maester-config.json` comme suit.

```json
{ "GlobalSettings": { "Recyf.CategorieEntite": "EE" } }
```

**Ce que vérifie le test.** [AD-DC-02](https://maester.dev/docs/tests/AD-DC-02) lit `EnableSMB1Protocol` sur `MSFT_SmbServerConfiguration` par la communication à distance PowerShell. Le pack compare les réponses aux contrôleurs de domaine recensés dans la forêt. Un nom court doit être unique dans cet inventaire pour identifier un contrôleur.

Le compte utilisé par `Connect-Maester` doit pouvoir ouvrir une session PowerShell par WinRM sur chaque contrôleur et lire la configuration SMB. Depuis un poste hors domaine, vérifiez l’écoute en HTTPS ou l’entrée WinRM `TrustedHosts` correspondant au contrôleur. Si la session échoue, vérifiez la résolution du nom, le réseau, le pare-feu et les droits du compte.

**Ce qu'une réussite étaye.** Chaque contrôleur recensé dans la forêt a fourni une configuration lisible et SMBv1 y est désactivé. Cette preuve technique pour la mesure 18.1-EE se limite au serveur SMB de ces contrôleurs. Elle ne couvre ni les postes, ni les serveurs membres, ni les clients SMB.

Un serveur SMBv1 actif entraîne un échec. Si aucun ne l’est parmi les réponses mais qu’un contrôleur manque, le test demande une vérification. Il est ignoré sans configuration reçue, ou sans inventaire lorsqu’aucune activation n’est établie.

**Interprétation.** L’entité détermine les ressources nécessaires à ses activités. Nous considérons que SMBv1, que Microsoft déprécie, est une ressource superflue. La mesure 18.2-EE prévoit sa désactivation ou sa désinstallation lorsque c’est possible.

**Ce que signifie un échec.** SMBv1 est activé sur au moins un contrôleur de domaine. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [AD-DC-02](https://maester.dev/docs/tests/AD-DC-02).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 18, mesure 18.1-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
