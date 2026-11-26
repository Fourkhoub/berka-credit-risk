-- Taux de défaut par tiers d'entrées mensuelles avant le prêt
WITH f AS (
    SELECT l.loan_id, l.is_default, l.payments,
           SUM(CASE WHEN t.type = 'PRIJEM' THEN t.amount ELSE 0 END)
             / COUNT(DISTINCT date_trunc('month', t.trans_date)) AS entrees_mensuelles
    FROM loan_enriched l
    JOIN trans_clean t ON t.account_id = l.account_id AND t.trans_date < l.loan_date
    GROUP BY l.loan_id, l.is_default, l.payments
), q AS (
    SELECT *, NTILE(3) OVER (ORDER BY entrees_mensuelles) AS tiers FROM f
)
SELECT tiers,
       ROUND(MIN(entrees_mensuelles)) AS entrees_min,
       ROUND(MAX(entrees_mensuelles)) AS entrees_max,
       COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut
FROM q
GROUP BY tiers
ORDER BY tiers;

-- Taux de défaut par tiers de taux d'effort (mensualité / entrées mensuelles)
WITH f AS (
    SELECT l.loan_id, l.is_default, l.payments,
           SUM(CASE WHEN t.type = 'PRIJEM' THEN t.amount ELSE 0 END)
             / COUNT(DISTINCT date_trunc('month', t.trans_date)) AS entrees_mensuelles
    FROM loan_enriched l
    JOIN trans_clean t ON t.account_id = l.account_id AND t.trans_date < l.loan_date
    GROUP BY l.loan_id, l.is_default, l.payments
), q AS (
    SELECT *,
           100.0 * payments / NULLIF(entrees_mensuelles, 0) AS taux_effort,
           NTILE(3) OVER (ORDER BY 100.0 * payments / NULLIF(entrees_mensuelles, 0)) AS tiers
    FROM f
)
SELECT tiers,
       ROUND(MIN(taux_effort), 1) AS effort_min_pct,
       ROUND(MAX(taux_effort), 1) AS effort_max_pct,
       COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut
FROM q
GROUP BY tiers
ORDER BY tiers;

-- Prêts avec un taux d'effort supérieur à 50 %
WITH f AS (
    SELECT l.loan_id, l.is_default, l.payments,
           COUNT(DISTINCT date_trunc('month', t.trans_date)) AS nb_mois,
           SUM(CASE WHEN t.type = 'PRIJEM' THEN t.amount ELSE 0 END)
             / COUNT(DISTINCT date_trunc('month', t.trans_date)) AS entrees_mensuelles
    FROM loan_enriched l
    JOIN trans_clean t ON t.account_id = l.account_id AND t.trans_date < l.loan_date
    GROUP BY l.loan_id, l.is_default, l.payments
)
SELECT loan_id, nb_mois,
       ROUND(entrees_mensuelles) AS entrees_mensuelles,
       payments,
       ROUND(100.0 * payments / entrees_mensuelles, 1) AS taux_effort,
       is_default
FROM f
WHERE 100.0 * payments / entrees_mensuelles > 50
ORDER BY taux_effort DESC;