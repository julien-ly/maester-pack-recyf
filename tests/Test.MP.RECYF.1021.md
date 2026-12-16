La mesure 8.1-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité protège les accès à ses systèmes d’information effectués à travers un système d’information tiers au moyen de mécanismes de chiffrement conformes aux recommandations de l’autorité nationale de sécurité des systèmes d’information (par exemple : VPN TLS ou IPSec, protocoles applicatifs chiffrés comme TLS, SSH, etc.). »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. L'entité déclare dans `Recyf.VersionTlsMinimale` la plus ancienne version de TLS, 1.2 ou 1.3, que ses services Azure peuvent accepter. Pour chaque compte de stockage, serveur Azure SQL, espace de noms Service Bus, espace de noms Event Hubs et application web d'App Service, le test lit par Azure Resource Graph la version minimale de TLS que règle la ressource. Une ressource réussit quand cette version est égale ou postérieure à celle déclarée, et échoue quand elle est antérieure, sauf dans le cas suivant. Avec `1.3` déclaré, les services ne permettent pas tous de l'imposer : Microsoft documente qu'Azure Storage accepte TLS 1.3 sans qu'on puisse l'imposer comme version minimale, et ne documente pas TLS 1.3 comme minimum d'Azure SQL Database ; on peut l'imposer à Service Bus, Event Hubs et App Service. Un compte de stockage ou un serveur Azure SQL réglé sur 1.2 demande donc une investigation au lieu d'un échec : pour Azure Storage, 1.2 est le plus haut minimum imposable ; pour Azure SQL, Microsoft ne documente pas 1.3 comme minimum imposable. Le test demande aussi une investigation quand la ressource ne règle aucune version minimale, ou qu'il ne sait pas la lire : la valeur par défaut du service s'applique alors, et le test ne la lit pas. Quand la lecture de la configuration des applications web est refusée, le test est ignoré et nomme le rôle Reader. Un refus d'Azure Resource Graph fait ignorer le test en nommant ce rôle ; une limitation (429), une erreur du service (5xx) ou une erreur sans code le termine en erreur, sans verdict.

Ne sont pas lus : si un compte de stockage ou une application web accepte aussi HTTP en clair (`supportsHttpsTrafficOnly`, `httpsOnly`), la version minimale de TLS du site de déploiement d'une application web (`scmMinTlsVersion`), les suites de chiffrement, TLS sur les autres types de ressources et sur les domaines personnalisés, et les clients qui se connectent. Le test ne demande aucune licence ; sa lecture demande le rôle Reader sur les abonnements. Il est ignoré tant que le réglage ne nomme pas de version :

```
"GlobalSettings": { "Recyf.VersionTlsMinimale": "1.2" }
```

**Ce qu'une réussite étaye.** Les services Azure lus refusent les connexions par des versions de TLS plus anciennes que celle que fixe l'entité. Ne sont pas lus : la conformité de ce chiffrement aux recommandations de l'ANSSI que cite la mesure, les suites de chiffrement acceptées, les accès par VPN ou SSH, les autres services, et les systèmes hors d'Azure. C'est une preuve technique pour 8.1-EI/EE, pour ces services Azure. Les ressources hors des abonnements Azure que cette connexion peut lire, les autres types de ressources, et les systèmes hors d'Azure, ne sont pas lus.

**Interprétation.** La mesure demande des mécanismes de chiffrement conformes aux recommandations de l'ANSSI. Le test ne lit aucune de ces recommandations : il montre qu'une version minimale de TLS est imposée aux services Azure, et lire ce réglage comme une part de la protection par chiffrement des accès venus d'un système tiers est notre lecture. La conformité aux recommandations de l'ANSSI n'est pas évaluée, comme pour `MP.RECYF.1012` et `MP.RECYF.1022`.

**Ce que signifie un échec.** Au moins une ressource lue accepte une version de TLS plus ancienne que celle de Recyf.VersionTlsMinimale. Lisez le détail sous **What Maester found**.

#### Correction

Réglez la version minimale de TLS de chaque ressource sur la version déclarée, ou sur 1.2 pour un compte de stockage ou un serveur Azure SQL quand 1.3 est déclaré : dans la configuration du compte de stockage, dans les paramètres réseau du serveur Azure SQL, dans les paramètres TLS/SSL de l'application web, et dans la configuration de l'espace de noms Service Bus ou Event Hubs.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 8, mesure 8.1-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Version minimale de TLS d'un compte de stockage (Azure Storage)](https://learn.microsoft.com/azure/storage/common/transport-layer-security-configure-minimum-version)

<!--- Results --->
%TestResult%
