La mesure 11.B.7-EE du ReCyF v2.5 de l'ANSSI dit :

> « Lorsqu’elles existent, les recommandations de l’autorité nationale de sécurité des systèmes d’information relatives au cœur de confiance sont mises en œuvre (par exemple : guide de sécurisation, guide de réponses à incidents, mémos techniques, recommandations issues des outils de revues de configurations). »

Elle ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [AD-KRBTGT-01](https://maester.dev/docs/tests/AD-KRBTGT-01) avec le nombre de jours de l'année écoulée, 365 ou 366, et rapporte son verdict. Ce contrôle lit la date du dernier changement du mot de passe du compte krbtgt du domaine Active Directory (`pwdLastSet`) et échoue quand elle remonte à plus de ce nombre de jours. Microsoft indique que le centre de distribution de clés (KDC) du domaine tire de ce mot de passe la clé qui chiffre et signe les tickets Kerberos. Le test demande une connexion à Active Directory, `Connect-Maester -Service ActiveDirectory` : sans elle, Maester le signale comme non exécuté (`OptInServiceNotConnected`).

**La recommandation lue.** La mesure 11.B.7-EE renvoie aux recommandations de l'ANSSI relatives au cœur de confiance, dont celles des outils de revue de configuration, et le ReCyF donne le Tier 0 d'un annuaire AD DS comme exemple de cœur de confiance (11.B.2-EE). Le recueil des points de contrôle Active Directory que publie l'ANSSI, relu le 15 décembre 2026, contient le point `vuln_krbtgt`, « Mot de passe du compte krbtgt inchangé depuis plus d'un an », classé au niveau 2. Le test reprend son délai d'un an : il n'a pas de réglage.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 11.B.7-EE pour le point vuln_krbtgt du recueil de l’ANSSI. Le mot de passe krbtgt du domaine a au plus un an selon la date lue. Une date absente fait également échouer le contrôle. AD-KRBTGT-01 compare l’âge lu au seuil annuel. L’heure locale du poste et l’heure UTC de la dernière modification peuvent décaler le verdict à proximité du seuil.

**Ce que signifie un échec.** Le dernier changement date de plus d’un an ou sa date est indisponible.

#### Correction

Réinitialisez deux fois le mot de passe du compte krbtgt, dans un domaine où la réplication entre contrôleurs de domaine fonctionne normalement. Le point `vuln_krbtgt` de l'ANSSI conseille le script que Microsoft met à disposition ; pour une réinitialisation manuelle, il recommande au moins 24 heures entre les deux changements, et de s'assurer que la réplication entre contrôleurs de domaine a bien eu lieu. La procédure de Microsoft demande, entre les deux, au moins la durée de vie maximale d'un ticket Kerberos, 10 heures par défaut. Voir la correction de [AD-KRBTGT-01](https://maester.dev/docs/tests/AD-KRBTGT-01).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 11, mesure 11.B.7-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [ANSSI, Points de contrôle Active Directory, consulté le 15/12/2026](https://cert.cyber.gouv.fr/uploads/ad_checklist.html)

<!--- Results --->
%TestResult%
