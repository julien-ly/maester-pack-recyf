Les mesures 11.A.1-EI/EE et 11.B.7-EE du ReCyF v2.5 de l'ANSSI disent :

> « Les actions d'administration sont effectuées exclusivement à partir de comptes d'administration et les comptes d'administration sont utilisés exclusivement pour les actions d'administration. Par exemple : le compte d’administration d’un poste utilisateur est utilisé exclusivement pour l’administration de ce poste. L’utilisateur de ce poste dispose d’un compte bureautique non administrateur pour son utilisation quotidienne. »

> « Lorsqu’elles existent, les recommandations de l’autorité nationale de sécurité des systèmes d’information relatives au cœur de confiance sont mises en œuvre (par exemple : guide de sécurisation, guide de réponses à incidents, mémos techniques, recommandations issues des outils de revues de configurations). »

11.A.1-EI/EE vise les entités importantes et les entités essentielles, 11.B.7-EE les seules entités essentielles. Ce test tourne pour toutes : chez une entité importante, son résultat paraît aussi sous 11.B.7-EE, qui ne la vise pas.

Ce test exécute le contrôle intégré [AD-SPN-12](https://maester.dev/docs/tests/AD-SPN-12) et rapporte son verdict. Ce contrôle lit le compte Administrateur intégré du domaine, d'identifiant relatif 500, et réussit quand il n'a aucun nom de principal de service (SPN) ; malgré son titre, il ne lit pas les autres membres du groupe Admins du domaine : la portée du test est ce seul compte. En échec, `AD-SPN-12` de Maester 3.0.0 écrit « Unable to retrieve Active Directory user SPN data », comme si la lecture avait échoué : le test garde son verdict et, quand il lit lui-même au moins une valeur de l'attribut `servicePrincipalName` du compte, remplace ce texte par le compte lu et le nombre de ces valeurs ; sinon le texte du contrôle reste. Le test lit d'abord les comptes d'utilisateur du domaine, et il est ignoré quand le compte Administrateur intégré n'en fait pas partie, car `AD-SPN-12` réussirait alors. La pull request [#2734](https://github.com/maester365/maester/pull/2734) propose de lui faire lire les membres du groupe Admins du domaine, imbriqués compris. Le test demande une connexion à Active Directory, `Connect-Maester -Service ActiveDirectory` : sans elle, Maester le signale comme non exécuté (`OptInServiceNotConnected`).

**La recommandation lue.** La mesure 11.B.7-EE renvoie aux recommandations de l'ANSSI relatives au cœur de confiance, dont celles des outils de revue de configuration, et le ReCyF donne le Tier 0 d'un annuaire AD DS comme exemple de cœur de confiance (11.B.2-EE). Le recueil des points de contrôle Active Directory que publie l'ANSSI, relu le 15 décembre 2026, contient le point `vuln_spn_priv`, « Comptes privilégiés avec SPN », classé au niveau 1. Le contrôle ne lit qu'un de ces comptes, l'Administrateur intégré : le lien est partiel.

**Ce qu'une réussite étaye.** Le compte Administrateur intégré du domaine ne déclare aucun nom de principal de service : aucun service n'est publié sous ce compte, et une attaque Kerberoasting ne peut pas le viser par ce moyen. Un service qui s'exécute sous ce compte sans nom de principal de service n'est pas vu. Ne sont pas lus : les autres membres du groupe Admins du domaine, les autres comptes d'administration, et ce que fait le compte. C'est une preuve technique pour 11.A.1-EI/EE et, pour ce compte seulement, pour le point `vuln_spn_priv` de 11.B.7-EE : les autres recommandations de l'ANSSI sur le cœur de confiance ne sont pas lues. Les contrôleurs de domaine des autres domaines, et les systèmes hors du domaine Active Directory, ne sont pas lus.

**Interprétation.** La mesure 11.A.1-EI/EE demande que les comptes d'administration servent exclusivement aux actions d'administration. Un nom de principal de service montre qu'un service est publié sous le compte : lire son absence comme un signe que le compte ne sert qu'à l'administration est notre lecture, et elle ne dit pas qu'aucun service ne tourne sous ce compte.

**Ce que signifie un échec.** Le compte Administrateur intégré du domaine a au moins un nom de principal de service. Le contrôle signale alors qu'il n'a pas pu lire les données : son propre texte est faux dans ce cas, et le test le remplace quand il lit lui-même ces noms. Lisez le résultat du contrôle sous **What Maester found**.

Si la lecture du compte est refusée, vérifiez les autorisations Active Directory dans le README. Un refus entraîne un test ignoré.

#### Correction

Suivez la correction de [AD-SPN-12](https://maester.dev/docs/tests/AD-SPN-12).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 11, mesures 11.A.1-EI/EE et 11.B.7-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [ANSSI, Points de contrôle Active Directory, consulté le 15/12/2026](https://cert.cyber.gouv.fr/uploads/ad_checklist.html)

<!--- Results --->
%TestResult%
