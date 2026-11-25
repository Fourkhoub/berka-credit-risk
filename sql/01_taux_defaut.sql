-- 1. Taux de defaut global
SELECT COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut_pct
FROM loan_enriched;

-- 2. Taux de defaut par tranche d'age au moment du pret
SELECT CASE WHEN age_au_pret < 30 THEN '1. moins de 30 ans'
            WHEN age_au_pret < 45 THEN '2. 30 a 44 ans'
            WHEN age_au_pret < 60 THEN '3. 45 a 59 ans'
            ELSE '4. 60 ans et plus' END AS tranche_age,
       COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut_pct
FROM loan_enriched
GROUP BY tranche_age
ORDER BY tranche_age;

-- 3. Taux de defaut par sexe du titulaire
SELECT sexe,
       COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut_pct
FROM loan_enriched
GROUP BY sexe
ORDER BY sexe;

-- 4. Taux de defaut par tranche de montant
SELECT CASE WHEN amount < 100000 THEN '1. moins de 100 k'
            WHEN amount < 200000 THEN '2. 100 a 200 k'
            ELSE '3. plus de 200 k' END AS tranche_montant,
       COUNT(*) AS nb_prets,
       SUM(is_default) AS nb_defauts,
       ROUND(100.0 * AVG(is_default), 1) AS taux_defaut_pct
FROM loan_enriched
GROUP BY tranche_montant
ORDER BY tranche_montant;