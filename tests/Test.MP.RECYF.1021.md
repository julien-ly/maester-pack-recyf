La mesure 8.1-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité protège les accès à ses systèmes d’information effectués à travers un système d’information tiers au moyen de mécanismes de chiffrement conformes aux recommandations de l’autorité nationale de sécurité des systèmes d’information (par exemple : VPN TLS ou IPSec, protocoles applicatifs chiffrés comme TLS, SSH, etc.). »

Elle vise les entités importantes et les entités essentielles.

Azure Resource Graph fournit les réglages TLS minimaux du stockage, des serveurs SQL, de Service Bus, d'Event Hubs, des applications web et de leurs emplacements de déploiement. Chaque emplacement a son propre réglage. Une valeur inférieure est à relever même si le service a retiré le protocole. Avec Recyf.VersionTlsMinimale à 1.3, un minimum de 1.2 sur le stockage ou SQL demande une investigation. Azure Storage ne permet pas d'imposer 1.3 et les pages du service Azure SQL ne donnent pas 1.3 comme minimum. Une valeur absente ou illisible demande aussi une investigation. Le test exclut HTTP, les réglages SCM, les suites de chiffrement, les domaines personnalisés, les clients et les autres services.

Ne sont pas lus : si un compte de stockage ou une application web accepte aussi HTTP en clair (`supportsHttpsTrafficOnly`, `httpsOnly`), la version minimale de TLS du site de déploiement d'une application web (`scmMinTlsVersion`), les suites de chiffrement, TLS sur les autres types de ressources et sur les domaines personnalisés, et les clients qui se connectent. Le test ne demande aucune licence ; sa lecture demande le rôle Reader sur les abonnements. Il est ignoré tant que le réglage ne nomme pas de version :

```
"GlobalSettings": { "Recyf.VersionTlsMinimale": "1.2" }
```

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 8.1-EI/EE. Chaque minimum TLS lu atteint Recyf.VersionTlsMinimale. Le test ne vérifie aucune négociation TLS. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Avec le rôle Reader sur un seul groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent Error.

**Interprétation.** La mesure demande des mécanismes de chiffrement conformes aux recommandations de l'ANSSI. Le test ne lit aucune de ces recommandations : il montre qu'une version minimale de TLS est imposée aux services Azure, et lire ce réglage comme une part de la protection par chiffrement des accès venus d'un système tiers est notre lecture. La conformité aux recommandations de l'ANSSI n'est pas évaluée, comme pour `MP.RECYF.1012` et `MP.RECYF.1022`.

**Ce que signifie un échec.** Au moins un réglage TLS minimal est à relever. Lisez le détail sous **What Maester found**.

#### Correction

Vérifiez chaque service et chaque emplacement séparément. Relevez les réglages inférieurs au seuil et examinez les services où ce seuil peut être indisponible.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 8, mesure 8.1-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Version minimale de TLS d'un compte de stockage (Azure Storage)](https://learn.microsoft.com/azure/storage/common/transport-layer-security-configure-minimum-version)
- [Autorisations dans Azure Resource Graph](https://learn.microsoft.com/azure/governance/resource-graph/overview#permissions-in-azure-resource-graph)
- [App Service TLS](https://learn.microsoft.com/azure/app-service/tls-minimum-version)
- [Azure SQL Database](https://learn.microsoft.com/azure/azure-sql/database/connectivity-settings)

<!--- Results --->
%TestResult%
