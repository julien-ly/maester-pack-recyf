La mesure 10.C.2-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Pour chaque utilisateur ou chaque processus automatique, l’entité n'attribue les droits d'accès qu’aux seules ressources nécessaires à la réalisation des activités et services de l’entité ou au maintien en condition opérationnelle ou de sécurité. »

Elle vise les entités importantes et les entités essentielles. Une application qui agit avec les autorisations qu'un utilisateur lui donne est un processus automatique au sens de la mesure.

Ce test exécute le contrôle intégré [EIDSCA.AP08](https://maester.dev/docs/tests/EIDSCA.AP08) et rapporte son verdict. Ce contrôle lit les stratégies de consentement qui permettent aux utilisateurs de consentir à des applications en leur propre nom (les entrées `ManagePermissionGrantsForSelf.*` de `permissionGrantPolicyIdsAssignedToDefaultUserRole`) :

- il réussit quand il n'y en a aucune, ou seulement `microsoft-user-default-low`, `microsoft-user-default-recommended` ou les deux ;
- il échoue quand `microsoft-user-default-legacy`, qui permet aux utilisateurs de consentir à toute autorisation qui ne demande pas d'administrateur, est attribuée ;
- il est ignoré quand Microsoft Graph ne renvoie pas cette liste, ou quand une autre stratégie est attribuée, comme une stratégie personnalisée ou la stratégie des clients de messagerie `microsoft-user-default-allow-consent-apps`, parce qu'une telle stratégie demande une revue manuelle, sauf si la stratégie héritée est aussi attribuée. Le test est alors ignoré lui aussi, avec la raison du contrôle. Un refus d’accès (401 ou 403) fait ignorer le test. Les autres erreurs de requête terminent le test en erreur.

**Ignoré dans la configuration par défaut de Microsoft.** Microsoft documente que laisser Microsoft gérer les réglages de consentement (`microsoft-user-default-recommended`) est la valeur par défaut d'un nouveau tenant, et que la stratégie des clients de messagerie est activée par défaut ; elle permet aux utilisateurs de consentir, pour quelques applications de messagerie répandues, aux autorisations que la stratégie recommandée met à part, dont celles sur les fichiers, les sites et les conversations. Avec les deux, le contrôle est ignoré. Vu lors des essais du pack NIS2, le 11 décembre 2026, dans un tenant réel utilisé comme lab avec Maester 3.0.0, avec les options du centre d'administration Microsoft Entra :

- ne pas autoriser le consentement des utilisateurs retire les deux entrées `ManagePermissionGrantsForSelf.*`, et le contrôle réussit ;
- autoriser le consentement des utilisateurs aux applications d'éditeurs vérifiés, pour des autorisations choisies, attribue `microsoft-user-default-low`, et le contrôle réussit ;
- laisser Microsoft gérer les réglages de consentement attribue `microsoft-user-default-recommended` et, avec l'option des clients de messagerie cochée, ce qu'elle est quand on choisit de nouveau ce réglage, la stratégie des clients de messagerie aussi : le contrôle est ignoré ;
- le même réglage avec l'option des clients de messagerie décochée ne laisse que `microsoft-user-default-recommended`, et le contrôle réussit. C'est le plus petit changement par rapport à la valeur par défaut qui fait réussir le contrôle.

Aucune de ces options n'a changé les stratégies de consentement propres aux ressources (`ManagePermissionGrantsForOwnedResource.*`), que le contrôle ne lit pas.

**Ce qu'une réussite étaye.** Les utilisateurs ne peuvent pas consentir à des applications en leur propre nom, ou seulement dans les limites de la stratégie à faible risque ou de la stratégie recommandée. C'est une preuve technique pour 10.C.2-EI/EE, pour les droits que les utilisateurs peuvent donner aux applications. La stratégie recommandée est gérée par Microsoft et suit ses recommandations, donc une réussite ne correspond pas à un ensemble fixe d'autorisations : Microsoft documente qu'elle permet aujourd'hui aux utilisateurs de consentir à toute autorisation déléguée à laquelle un utilisateur peut consentir, sauf une liste d'autorisations nommées sur les fichiers, les sites, la messagerie, les calendriers, les conversations, les réunions en ligne, les contacts, les tâches et les personnes dans Microsoft Graph, et quatre autorisations de protocole d'Exchange Online. Une autorisation que la liste ne nomme pas n'est pas mise à part. Microsoft documente aussi qu'un changement de ces réglages ne vaut que pour les consentements à venir : ceux donnés avant restent, et le contrôle ne les lit pas. Il ne lit pas non plus le consentement que permet un rôle, comme Application Developer. La mesure 10.C.2-EI/EE a quatre autres tests dans ce pack : `MP.RECYF.1003` pour les invités, `MP.RECYF.1009` pour l'inscription d'applications, `MP.RECYF.1030` pour les pipelines d'Azure DevOps et `MP.RECYF.1031` pour les permissions de base de l'organisation GitHub. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure demande de n'attribuer des droits d'accès qu'aux seules ressources nécessaires ; le contrôle lit ce que les utilisateurs peuvent laisser les applications faire en leur nom. Lire le consentement des utilisateurs aux applications comme une attribution de droits d'accès est notre lecture.

**Ce que signifie un échec.** La stratégie héritée est attribuée : les utilisateurs peuvent consentir à toute autorisation qui ne demande pas d'administrateur. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [EIDSCA.AP08](https://maester.dev/docs/tests/EIDSCA.AP08). Pour garder le réglage que gère Microsoft, décochez l'option des clients de messagerie. Voir [Configure how users consent to applications](https://learn.microsoft.com/entra/identity/enterprise-apps/configure-user-consent).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.C.2-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Manage app consent policies (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/enterprise-apps/manage-app-consent-policies)

<!--- Results --->
%TestResult%
