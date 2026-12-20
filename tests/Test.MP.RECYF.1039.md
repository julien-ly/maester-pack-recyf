La mesure 12.3-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité s’assure de la définition et de la mise en œuvre des mécanismes permettant d’analyser et de qualifier les événements remontés et d’identifier les incidents potentiels ou avérés. »

Elle vise les entités importantes et les entités essentielles.

Les deux contrôles doivent réussir.

- Le pack utilise `CISA.MS.EXO.16.1` si Maester le propose. Sinon, il applique la même règle aux données de `Get-MtExo -Request ProtectionAlert`. Il compte les lignes dont l’`ExchangeObjectId` figure dans la liste attendue et dont `NotificationEnabled` est activé. Il en faut exactement six, ou sept si `Get-MtLicenseInformation -Product MdoV2` indique le Plan 2. La septième stratégie concerne les clics sur des URL potentiellement malveillantes. Une liste vide échoue. Comme dans Maester 3.0.0, un doublon peut masquer une stratégie manquante.
- [ORCA.242](https://maester.dev/docs/tests/ORCA.242) vérifie que les alertes qui déclenchent l’investigation et la réponse automatisées sont actives parmi les alertes système renvoyées. Une alerte absente reste hors de son décompte.

Le test échoue si un contrôle échoue. Sinon, une erreur prime sur une lecture ignorée, par exemple pour un accès refusé. Le test et `ORCA.242` déclarent le prérequis `ATP_ENTERPRISE`. Depuis la correction de Maester #2951, `ORCA.242` est aussi ignoré si la session Exchange Online ne donne pas accès à `Get-AtpPolicyForO365`.

**Ce qu'une réussite étaye.** Les stratégies d’alerte sont réglées pour notifier et les alertes évaluées par ORCA sont actives. L’investigation et la réponse automatisées demandent le Plan 2. Une réussite ne démontre ni sa présence, ni l’envoi ou la réception des notifications, ni la qualification ou le traitement d’un incident. Cette preuve technique pour 12.3-EI/EE se limite aux menaces de la messagerie de ce tenant Microsoft 365.

**Ce que signifie un échec.** Le nombre de lignes dont la notification est activée diffère du nombre attendu ou ORCA a trouvé une alerte désactivée. Lisez les résultats sous **What Maester found**.

#### Correction

Dans Microsoft Defender, comparez les [stratégies d’alerte](https://security.microsoft.com/alertpoliciesv2) aux [six ou sept stratégies de Maester 3.0.0](https://github.com/maester365/maester/blob/c176c6631ed37fcd3bfbc8ae2182d45a05888a3c/tests/cisa/exchange/Test.CISA.MS.EXO.16.1.ps1#L41-L51). Vérifiez pour chacune le réglage de notification et les destinataires. Pour les alertes désactivées, suivez les indications d’[ORCA.242](https://maester.dev/docs/tests/ORCA.242).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 12, mesure 12.3-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
