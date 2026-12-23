La mesure 10.A.1-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Les utilisateurs et les processus automatiques accédant aux ressources des systèmes d’information de l’entité disposent de comptes individuels. Les utilisateurs peuvent, le cas échéant, disposer de plusieurs comptes individuels. »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute le contrôle intégré [CIS.M365.1.2.2](https://maester.dev/docs/tests/CIS.M365.1.2.2) et rapporte son verdict. Ce contrôle liste les boîtes partagées d'Exchange Online, lit dans Microsoft Graph si le compte d'utilisateur Microsoft Entra de chacune est activé (`accountEnabled`), et réussit quand aucun des comptes que Microsoft Graph renvoie ne l'est. Il est ignoré quand le tenant n'a pas de boîte partagée. Le test demande une connexion à Exchange Online et à Microsoft Graph. Dans Maester 3.0.0, un compte que Microsoft Graph ne renvoie pas n'est pas compté : avec Exchange Online et Microsoft Graph connectés à deux tenants différents, par exemple, le contrôle peut réussir sans avoir lu aucun compte. Le test rapproche donc d'abord chaque boîte partagée de son compte par son ID d'objet (`ExternalDirectoryObjectId`), et demande une investigation, sans exécuter le contrôle, si le compte manque ou si `accountEnabled` ne vaut ni vrai ni faux. Connectez les deux au même tenant. Une commande `Get-EXOMailbox` indisponible ou un refus de lecture des boîtes partagées par Exchange Online fait ignorer le test, en nommant les rôles Exchange qui les lisent ; un refus de lecture des comptes dans Microsoft Graph le fait ignorer en nommant User.Read.All. Une limitation (429), une erreur du service (5xx) ou une erreur sans code termine le test en erreur, sans verdict.

**Ce qu'une réussite étaye.** Aucune boîte partagée n'accepte de connexion directe à son compte, donc aucune ne peut servir de compte auquel plusieurs personnes se connectent. Microsoft documente qu'une boîte partagée n'est pas faite pour une connexion directe avec son compte d'utilisateur, dont le mot de passe est généré par le système, et qu'on y accède depuis sa propre boîte, avec les autorisations reçues. Ne sont pas lus : qui accède aux boîtes, et avec quel compte. C'est une preuve technique pour 10.A.1-EI/EE, pour le blocage de la connexion directe aux boîtes partagées seulement. Les autres comptes qu'utilisent plusieurs personnes, comme un compte d'utilisateur dont le mot de passe est partagé, ne sont pas lus. La mesure 10.A.3-EI/EE, qui encadre les comptes partagés qu'une entité garde par exception, n'est pas concernée : une boîte dont la connexion est bloquée n'est pas un compte partagé. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Quand il est ignoré.** Le tenant n'a pas de boîte partagée, donc le contrôle n'a rien à lire : le test n'est pas une réussite. Microsoft documente qu'une boîte partagée créée dans le centre d'administration Microsoft 365 a la connexion bloquée par défaut, et que la création d'une boîte partagée dans Exchange Online crée aussi un compte d'utilisateur actif. Lors des essais du pack NIS2, le 12 décembre 2026, dans le tenant réel utilisé comme lab, une boîte créée avec `New-Mailbox -Shared` avait pourtant son compte désactivé dès la création.

**Interprétation.** Une boîte partagée dont le compte peut se connecter est lue comme un compte qui n'est pas individuel, puisque plusieurs personnes peuvent s'en servir. Le contrôle lit les boîtes partagées, pas les autres comptes partagés.

**Ce que signifie un échec.** Au moins une boîte partagée a un compte activé. Lisez le résultat du contrôle sous **What Maester found**, qui les liste.

#### Correction

Suivez la correction de [CIS.M365.1.2.2](https://maester.dev/docs/tests/CIS.M365.1.2.2) : bloquez la connexion du compte de chaque boîte partagée que le contrôle liste.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.A.1-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [About shared mailboxes (Microsoft 365)](https://learn.microsoft.com/microsoft-365/admin/email/about-shared-mailboxes)
- [Create a shared mailbox (Microsoft 365)](https://learn.microsoft.com/microsoft-365/admin/email/create-a-shared-mailbox)
- [Shared mailboxes in Exchange Online](https://learn.microsoft.com/exchange/collaboration-exo/shared-mailboxes)

<!--- Results --->
%TestResult%
