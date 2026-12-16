La mesure 11.B.7-EE du ReCyF v2.5 de l'ANSSI dit :

> « Lorsqu’elles existent, les recommandations de l’autorité nationale de sécurité des systèmes d’information relatives au cœur de confiance sont mises en œuvre (par exemple : guide de sécurisation, guide de réponses à incidents, mémos techniques, recommandations issues des outils de revues de configurations). »

Elle ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [AD-KRBTGT-01](https://maester.dev/docs/tests/AD-KRBTGT-01) avec le nombre de jours de l'année écoulée, 365 ou 366, et rapporte son verdict. Ce contrôle lit la date du dernier changement du mot de passe du compte krbtgt du domaine Active Directory (`pwdLastSet`) et échoue quand elle remonte à plus de ce nombre de jours. Microsoft indique que le centre de distribution de clés (KDC) du domaine tire de ce mot de passe la clé qui chiffre et signe les tickets Kerberos. Le test demande une connexion à Active Directory, `Connect-Maester -Service ActiveDirectory` : sans elle, Maester le signale comme non exécuté (`OptInServiceNotConnected`).

**La recommandation lue.** La mesure 11.B.7-EE renvoie aux recommandations de l'ANSSI relatives au cœur de confiance, dont celles des outils de revue de configuration, et le ReCyF donne le Tier 0 d'un annuaire AD DS comme exemple de cœur de confiance (11.B.2-EE). Le recueil des points de contrôle Active Directory que publie l'ANSSI, relu le 15 décembre 2026, contient le point `vuln_krbtgt`, « Mot de passe du compte krbtgt inchangé depuis plus d'un an », classé au niveau 2. Le test reprend son délai d'un an : il n'a pas de réglage.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Le mot de passe du compte krbtgt a changé il y a au plus un an ; une date absente fait échouer le contrôle : le domaine ne présente pas le point `vuln_krbtgt`. C'est une preuve technique pour 11.B.7-EE, pour ce point de contrôle seulement : les autres recommandations de l'ANSSI sur le cœur de confiance ne sont pas lues. Le contrôle ne montre ni que le mot de passe a été réinitialisé deux fois, comme le demandent l'ANSSI et la procédure de Microsoft, ni un changement après un soupçon de compromission. Seul ce domaine Active Directory est lu : les autres domaines et forêts, Microsoft Entra ID et les autres annuaires ne le sont pas.

**Ce que signifie un échec.** Le mot de passe du compte krbtgt a changé pour la dernière fois il y a plus d'un an, ou sa date de changement n'est pas lue : le contrôle compte alors une date absente comme dépassée. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Réinitialisez deux fois le mot de passe du compte krbtgt, dans un domaine où la réplication entre contrôleurs de domaine fonctionne normalement. Le point `vuln_krbtgt` de l'ANSSI conseille le script que Microsoft met à disposition ; pour une réinitialisation manuelle, il recommande au moins 24 heures entre les deux changements, et de s'assurer que la réplication entre contrôleurs de domaine a bien eu lieu. La procédure de Microsoft demande, entre les deux, au moins la durée de vie maximale d'un ticket Kerberos, 10 heures par défaut. Voir la correction de [AD-KRBTGT-01](https://maester.dev/docs/tests/AD-KRBTGT-01).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 11, mesure 11.B.7-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [ANSSI, Points de contrôle Active Directory, consulté le 15/12/2026](https://cert.cyber.gouv.fr/uploads/ad_checklist.html)

<!--- Results --->
%TestResult%
