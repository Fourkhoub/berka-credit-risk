-- Nombre de prêts avec un historique avant le prêt
SELECT COUNT(DISTINCT l.loan_id) AS nb_prets_avec_historique
FROM loan_enriched l
JOIN trans_clean t ON t.account_id = l.account_id AND t.trans_date < l.loan_date;

-- Taux de défaut par tiers de solde moyen avant le prêt
WITH s AS (
    SELECT l.loan_id, l.is_default,
           AVG(t.balance) AS solde_moyen
    FROM loan_enriched l
    JOIN trans_clean t ON t.account_id = l.account_id AND t.trans_date < l.loan_date
    GROUP BY l.loan_id, l.is_default
), q AS (
    SELECT *, NTILE(3) OVER (ORDER BY solde_moyen) AS tiers FROM s
)
SELECT tiers,
       ROUND(MIN(solde_moyen)) AS solde_moyen_min,
       ROUND(MAX(solde_moyen)) AS solde_moyen_max,
       COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut
FROM q
GROUP BY tiers
ORDER BY tiers;

-- Taux de défaut selon un solde négatif avant le prêt
WITH s AS (
    SELECT l.loan_id, l.is_default,
           MIN(t.balance) AS solde_le_plus_bas
    FROM loan_enriched l
    JOIN trans_clean t ON t.account_id = l.account_id AND t.trans_date < l.loan_date
    GROUP BY l.loan_id, l.is_default
)
SELECT CASE WHEN solde_le_plus_bas < 0 THEN 'oui' ELSE 'non' END AS solde_negatif,
       COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut
FROM s
GROUP BY solde_negatif
ORDER BY solde_negatif;

-- Détail des prêts avec un solde négatif avant le prêt
SELECT l.loan_id, l.loan_date, l.status,
       MIN(t.trans_date) AS premier_solde_negatif,
       MAX(t.trans_date) AS dernier_solde_negatif,
       COUNT(*) AS nb_transactions_negatives,
       MIN(t.balance) AS solde_le_plus_bas
FROM loan_enriched l
JOIN trans_clean t ON t.account_id = l.account_id
                  AND t.trans_date < l.loan_date
                  AND t.balance < 0
GROUP BY l.loan_id, l.loan_date, l.status
ORDER BY l.loan_date;

-- Comptes ayant eu un solde négatif, avec ou sans prêt
SELECT account_id IN (SELECT account_id FROM loan_clean) AS a_un_pret,
       COUNT(DISTINCT account_id) AS nb_comptes_negatifs
FROM trans_clean
WHERE balance < 0
GROUP BY a_un_pret;

-- Défaut selon un solde négatif à n'importe quel moment
SELECT l.is_default,
       COUNT(DISTINCT l.loan_id) AS nb_prets
FROM loan_enriched l
WHERE l.account_id IN (SELECT account_id FROM trans_clean WHERE balance < 0)
GROUP BY l.is_default;