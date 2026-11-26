-- Taux de défaut par montant et durée
SELECT
    CASE WHEN amount < 100000 THEN '1. moins de 100 k'
         WHEN amount < 200000 THEN '2. 100 à 200 k'
         ELSE '3. 200 k et plus' END AS tranche_montant,
    CASE WHEN duration <= 24 THEN 'courte (12-24 mois)'
         ELSE 'longue (36-60 mois)' END AS duree,
    COUNT(*) AS nb_prets,
    SUM(is_default) AS nb_defauts,
    ROUND(100.0 * AVG(is_default), 1) AS taux_defaut
FROM loan_enriched
GROUP BY tranche_montant, duree
ORDER BY tranche_montant, duree;

-- Taux de défaut par tiers de salaire moyen du district
WITH t AS (
    SELECT *, NTILE(3) OVER (ORDER BY salaire_moyen) AS tiers
    FROM loan_enriched
)
SELECT
    tiers,
    MIN(salaire_moyen) AS salaire_min,
    MAX(salaire_moyen) AS salaire_max,
    COUNT(*) AS nb_prets,
    SUM(is_default) AS nb_defauts,
    ROUND(100.0 * AVG(is_default), 1) AS taux_defaut
FROM t
GROUP BY tiers
ORDER BY tiers;

-- Taux de défaut par tiers de chômage 1995 du district
WITH t AS (
    SELECT *, NTILE(3) OVER (ORDER BY chomage_1995) AS tiers
    FROM loan_enriched
    WHERE chomage_1995 IS NOT NULL
)
SELECT
    tiers,
    MIN(chomage_1995) AS chomage_min,
    MAX(chomage_1995) AS chomage_max,
    COUNT(*) AS nb_prets,
    SUM(is_default) AS nb_defauts,
    ROUND(100.0 * AVG(is_default), 1) AS taux_defaut
FROM t
GROUP BY tiers
ORDER BY tiers;