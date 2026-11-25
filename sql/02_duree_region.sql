-- 1. Taux de defaut par duree du pret
SELECT duration AS duree_mois,
       COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut_pct
FROM loan_enriched
GROUP BY duration
ORDER BY duration;

-- 2. Concentration du risque : poids des gros prets
SELECT CASE WHEN amount >= 200000 THEN '2. 200 k et plus' ELSE '1. moins de 200 k' END AS segment,
       COUNT(*) AS nb_prets,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS part_prets_pct,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * SUM(is_default) / SUM(SUM(is_default)) OVER (), 1) AS part_defauts_pct
FROM loan_enriched
GROUP BY segment
ORDER BY segment;

-- 3. Taux de defaut par region
SELECT region,
       COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut_pct
FROM loan_enriched
GROUP BY region
ORDER BY taux_defaut_pct DESC;