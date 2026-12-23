La mesure 8.5-EE du ReCyF v2.5 de l'ANSSI dit :

> « Les mémoires de masse (par exemple : les « disques ») des postes de travail et équipements mobiles permettant aux personnels et prestataires de l’entité d’accéder à distance aux systèmes d’information depuis un lieu qui n’est pas maîtrisé par l’entité, sont en permanence protégées par des mécanismes de chiffrement et d’authentification conformes à l’état de l’art tel que recommandé par l’autorité nationale de sécurité des systèmes d’information (par exemple : disques chiffrés avec code PIN exigé pour le déchiffrement au démarrage). »

Elle ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [MT.1123](https://maester.dev/docs/tests/MT.1123) et rapporte son verdict. Ce contrôle réussit quand une stratégie Intune pour Windows, un profil de chiffrement de disque de la sécurité des points de terminaison ou une stratégie du catalogue de paramètres, règle BitLocker sur le chiffrement du disque entier plutôt que du seul espace utilisé, pour le lecteur du système, que la stratégie soit affectée ou non. Le test est ignoré quand le contrôle ne rend pas de verdict, faute de licence ou de connexion par exemple.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Au moins une stratégie Intune que cette connexion peut lire, affectée ou non, choisit le chiffrement intégral comme type BitLocker du lecteur système. L’obligation de chiffrer ne détermine pas le verdict. MT.1123 affiche RequireDeviceEncryption à part. Il ne vérifie ni l’état du disque ni l’authentification au démarrage.

**Interprétation.** La mesure demande des mécanismes de chiffrement conformes à l'état de l'art tel que le recommande l'ANSSI. Le contrôle ne lit aucune de ces recommandations : il montre qu'une stratégie règle le chiffrement du disque entier, et lire ce réglage comme une part de la protection permanente des disques que demande la mesure est notre lecture. La conformité aux recommandations de l'ANSSI n'est pas évaluée, comme pour `MP.RECYF.1012` et `MP.RECYF.1021`.

**Ce que signifie un échec.** Aucune stratégie Intune ne règle BitLocker sur le chiffrement du disque entier. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [MT.1123](https://maester.dev/docs/tests/MT.1123).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 8, mesure 8.5-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
