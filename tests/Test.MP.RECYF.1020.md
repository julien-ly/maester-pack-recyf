La mesure 7.A.1-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité cloisonne physiquement et/ou logiquement l’ensemble de ses systèmes d’information vis-à-vis des autres systèmes d’information, y compris des systèmes d’information pour lesquels elle a décidé de ne pas appliquer les objectifs de sécurité et les systèmes d’information tiers (par exemple : cloisonnement logique par VLAN – réseau local virtuel - (réseau), par VM – machine virtuelle - (calcul) ou par volume (stockage)). »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. L'entité déclare dans `Recyf.EtiquetteRessourcesCritiques` l'étiquette, sous la forme Nom=Valeur, qui marque ses ressources Azure critiques. Le nom se compare sans tenir compte de la casse, comme le fait Azure pour les noms d'étiquette, et la valeur exactement. Le nom refuse l'apostrophe, le guillemet, la barre oblique inverse, les caractères de contrôle et les caractères `<`, `>`, `%`, `&`, `?` et `/`, qu'Azure refuse dans un nom d'étiquette ; la valeur ne refuse que les quatre premiers, pour que la valeur reste une chaîne dans la requête. Le test lit par Azure Resource Graph les ressources qui la portent, leur accès au réseau public et leurs règles de pare-feu, leurs points de terminaison privés, et les adresses IP publiques des interfaces réseau des machines virtuelles. Une ressource réussit quand son accès au réseau public vaut `Disabled`, et une machine virtuelle quand aucune de ses interfaces réseau n'a d'adresse IP publique en propre. Une ressource échoue quand ses règles réseau admettent tous les réseaux (`networkAcls` avec l'action par défaut `Allow`), ou quand une machine virtuelle a une adresse IP publique.

Le test demande une investigation quand l'accès public est limité à des réseaux ou à des adresses choisis, qu'il ne peut pas comparer à ce que l'entité tient pour tiers ; quand la ressource est protégée par un périmètre de sécurité réseau, dont il ne lit pas les règles ; quand l'accès public est activé sur un type dont il ne lit pas les règles de pare-feu, comme Azure SQL ; ou quand le type de ressource n'expose aucun des deux réglages ; ou quand une interface réseau qu'une machine virtuelle déclare n'a pas pu être lue, ou ne l'a été qu'en partie, car une interface illisible n'est jamais comptée comme privée : Azure Resource Graph ne développe par défaut que 128 configurations IP d'une interface, le test porte cette limite à 2 000, son maximum, et compare le nombre développé à celui de l'interface. Les points de terminaison privés sont comptés et montrés, pas exigés. Un refus d'Azure Resource Graph fait ignorer le test en nommant le rôle ; une limitation (429), une erreur du service (5xx) ou une erreur sans code le termine en erreur, sans verdict. Ne sont pas lus : les équilibreurs de charge publics, Application Gateway, Front Door, Azure Bastion et les règles NAT, qui peuvent publier une ressource sans adresse publique en propre, les règles des périmètres de sécurité réseau, les groupes de sécurité réseau, Azure Firewall et les plages d'adresses d'un pare-feu.

Le test ne demande aucune licence ; sa lecture demande le rôle Reader sur les abonnements. Il est ignoré tant que le réglage ne nomme pas l'étiquette des ressources critiques :

```
"GlobalSettings": { "Recyf.EtiquetteRessourcesCritiques": "<Nom>=<Valeur>" }
```

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 7.A.1-EI/EE pour les ressources marquées par Recyf.EtiquetteRessourcesCritiques. Aucune ne présente d'accès réseau public en propre. Les ressources sans étiquette et les systèmes hors d'Azure restent hors du périmètre. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Avec le rôle Reader sur un seul groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent Error.

**Interprétation.** La mesure demande que l'entité cloisonne ses systèmes d'information vis-à-vis des autres, systèmes tiers compris, par exemple par un cloisonnement logique. Le test montre que les ressources étiquetées n'ont pas d'accès au réseau public en propre : lire cette absence comme un cloisonnement logique vis-à-vis d'Internet, et donc des systèmes tiers, est notre lecture. Elle ne dit pas comment ces ressources sont séparées des autres systèmes de l'entité.

**Ce que signifie un échec.** Au moins une ressource étiquetée admet les connexions de tous les réseaux publics, ou une machine virtuelle étiquetée a sa propre adresse IP publique. Lisez le détail sous **What Maester found**.

#### Correction

Désactivez l'accès au réseau public de chaque ressource étiquetée et atteignez-la par des points de terminaison privés, ou retirez les adresses IP publiques des machines virtuelles étiquetées et atteignez-les par Azure Bastion ou un VPN.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 7, mesure 7.A.1-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Points de terminaison privés (Azure Private Link)](https://learn.microsoft.com/azure/private-link/private-endpoint-overview)
- [Autorisations dans Azure Resource Graph](https://learn.microsoft.com/azure/governance/resource-graph/overview#permissions-in-azure-resource-graph)

<!--- Results --->
%TestResult%
