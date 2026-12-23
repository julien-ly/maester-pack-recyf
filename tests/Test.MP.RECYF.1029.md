La mesure 10.B.4-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’élément secret d’un compte n’est connu, que des utilisateurs autorisés à utiliser le compte (par exemple : les mots de passe des comptes partagés peuvent être stockés dans un coffre-fort de mots de passe). »

Elle vise les entités importantes et les entités essentielles.

Ce test lit d'abord les objets de stratégie de groupe du domaine et leurs fichiers SYSVOL. Il est ignoré quand aucun objet n'est lu, ou quand les fichiers SYSVOL d'un objet ne peuvent pas l'être, l'une des deux recherches restant sans résultat ou, à partir de Maester 3.1.0, le rapport de l'objet portant des erreurs de lecture, car les contrôles de Maester 3.0.0 comptent un tel objet comme sain ; sauf quand un fichier lu contient un secret : les contrôles s'exécutent alors, et ils échouent. Lorsque les deux contrôles existent encore, comme sur Maester 3.0.0, des rapports lisibles sans secret détecté demandent une investigation avant tout appel aux contrôles. Maester peut alors omettre des erreurs de lecture de fichiers. En présence d’un secret, les deux contrôles sont exécutés.

- [AD-GPOREP-17](https://maester.dev/docs/tests/AD-GPOREP-17) lit les fichiers de préférences de stratégie de groupe de chaque objet dans SYSVOL et réussit quand aucun ne contient d'attribut `cpassword`, dont Microsoft a publié la clé ;
- [AD-GPOREP-19](https://maester.dev/docs/tests/AD-GPOREP-19) lit les mêmes fichiers et les modèles de sécurité, et réussit quand aucun ne contient en clair l'un des dix mots de passe par défaut courants que liste le contrôle.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Quand le test est ignoré faute de pouvoir exécuter les contrôles, et qu'un fichier lu contient déjà un secret, la raison le dit. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. La pull request [#2840](https://github.com/maester365/maester/pull/2840), fusionnée le 15 décembre 2026 pour Maester 3.1.0, fond `AD-GPOREP-19` dans `AD-GPOREP-17`, qui lit alors les deux secrets et se termine en erreur quand la lecture de SYSVOL est incomplète. Le test exige `AD-GPOREP-17`, exécute `AD-GPOREP-19` quand il existe encore et qu’un secret a été signalé, et n'accepte son absence que quand ce Maester inscrit la fusion dans sa table des étiquettes de Maester 2.x (`assets/Maester.LegacyTags.json`, où l'étiquette `AD-GPOREP-19` sélectionne alors `AD-GPOREP-17`) : une découverte des contrôles qui échoue ferait aussi disparaître `AD-GPOREP-19`, et le test est alors ignoré. Le test demande une connexion à Active Directory, `Connect-Maester -Service ActiveDirectory` : sans elle, Maester le signale comme non exécuté (`OptInServiceNotConnected`).

**Ce qu'une réussite étaye.** Aucun fichier de préférences de stratégie de groupe que les contrôles ont lu dans SYSVOL ne contient d'attribut `cpassword`, ni l'un des mots de passe par défaut courants que liste le contrôle ; tout utilisateur du domaine lit ces fichiers. Ne sont pas lus : les autres mots de passe en clair dans SYSVOL, les scripts, les fichiers que le contrôle ne sait pas analyser, et les secrets hors de SYSVOL. C'est une preuve technique pour 10.B.4-EI/EE, pour les mots de passe que pose la stratégie de groupe. Les contrôleurs de domaine des autres domaines, et les systèmes hors du domaine Active Directory, ne sont pas lus.

**Interprétation.** La mesure demande que le secret d'un compte ne soit connu que des utilisateurs autorisés à l'utiliser. Tout utilisateur du domaine lit SYSVOL : un mot de passe qu'on y trouve est connu de tous. Les contrôles repèrent un cas où le secret est à coup sûr exposé : lire leur absence comme une condition pour que le secret reste connu des seuls autorisés est notre lecture.

**Ce que signifie un échec.** Au moins un objet de stratégie de groupe contient un attribut `cpassword`, ou l'un des mots de passe par défaut courants, dans ses fichiers SYSVOL. Lisez les résultats des contrôles sous **What Maester found**.

Maester 3.0 peut omettre des erreurs de lecture de fichiers SYSVOL. Vérifiez ces fichiers avant de conclure à une absence de mot de passe. Un secret détecté entraîne toujours un échec. Une GPO liée sans rapport empêche une réussite. Les dossiers SYSVOL orphelins sans objet dans l’annuaire restent hors inventaire.

#### Correction

Suivez les corrections de [AD-GPOREP-17](https://maester.dev/docs/tests/AD-GPOREP-17) et de [AD-GPOREP-19](https://maester.dev/docs/tests/AD-GPOREP-19), et changez les mots de passe qui étaient exposés.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.B.4-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
