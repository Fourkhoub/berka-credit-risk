# Synthèse : quels prêts font défaut ?

Analyse de 682 prêts d'une banque tchèque (jeu de données Berka, 1993-1998). Un prêt est « en défaut » s'il a le statut B (terminé non remboursé) ou D (en cours, client en retard) : 76 prêts, soit 11,1 %.

## Ce qu'il faut retenir

Le risque se lit dans la **situation du compte avant l'octroi** (découvert, poids de la mensualité), pas dans le profil du client (âge, sexe, région).

| Signal | Résultat | Solidité |
| --- | --- | --- |
| Découvert avant le prêt | 27 prêts sur 27 en défaut, soit 36 % des 76 défauts | Très forte, mais petit effectif |
| Taux d'effort observé (mensualité ÷ entrées mensuelles du compte) | 4,8 % de défaut dans le tiers le plus léger, 17,6 % dans le plus lourd | Confirmé après correction des tests multiples (p = 0,0007) |
| Montant du prêt | 200 k et plus : 27 % des prêts mais 46 % des défauts (18,9 % de défaut) | Confirmé seul (p = 0,017), mais il passe par le taux d'effort |
| Âge, sexe, région, durée, salaire et chômage du district | Écarts compatibles avec le hasard | Aucun effet démontré |

## Recommandations

1. **Traiter tout découvert avant l'octroi comme un motif d'analyse renforcée.** Les 27 emprunteurs concernés ont tous fait défaut. Cette règle seule repère 36 % des défauts avant qu'ils n'arrivent.
2. **Surveiller le taux d'effort à l'octroi, avec un seuil d'alerte vers 50 %.** Au-delà, 34 prêts, dont 13 en défaut (38 %), contre 11,1 % en moyenne. Chaque point de taux d'effort supplémentaire multiplie le risque d'environ 1,03, soit environ ×1,35 pour 10 points.
3. **Juger les gros montants sur la mensualité, pas sur le montant seul.** À taux d'effort égal, le montant n'ajoute presque pas de risque (p = 0,084) : un gros prêt est risqué parce que sa mensualité pèse lourd.
4. **Ne pas segmenter par âge, sexe ou région.** Aucun effet démontré, et l'âge et le sexe sont des critères sensibles.
5. **Combiner les deux signaux dans un score simple.** Règle du découvert, plus le taux d'effort dans une régression logistique : en signalant 158 prêts sur 682 (23 %), on repère 47 défauts sur 76 (62 %). Un signalement au hasard de 23 % des prêts en repérerait environ 17.

## Limites

- **Petit échantillon** : 76 défauts, dont 27 pour le découvert. Les taux par segment sont approximatifs.
- **Règle du découvert établie sur toutes les données** : le 27 sur 27 est un peu flatteur et doit être confirmé sur de nouveaux clients. Le solde négatif après l'octroi est quasiment le défaut lui-même (les 76 prêts concernés sont exactement les 76 défauts) : seul l'historique antérieur au prêt est utilisé.
- **Taux d'effort observé** : on ne voit que l'argent qui arrive sur ce compte. Un client peut être payé ailleurs, ce qui gonfle son taux.
- **Modèle modeste** : AUC d'environ 0,67 en validation croisée, sur 655 prêts dont 49 défauts. Il complète la règle du découvert, il ne la remplace pas.
- **Définition du défaut** : le statut D mélange des prêts en cours dont l'issue finale n'est pas connue.
- **Corrélation, pas causalité** : les signaux annoncent le défaut, ils ne l'expliquent pas. Données anciennes (1993-1998).

## Méthode

Chargement et nettoyage dans DuckDB, indicateurs en SQL, tests du khi-deux et de Fisher avec correction de Bonferroni (9 tests), régression logistique évaluée en validation croisée, dashboard Power BI.
