import duckdb

con = duckdb.connect("berka.duckdb")

con.execute("CREATE OR REPLACE TABLE district_clean AS SELECT A1 AS district_id, A2 AS district_name, A3 AS region, A4 AS nb_habitants, A5 AS nb_communes_moins_500, A6 AS nb_communes_500_1999, A7 AS nb_communes_2000_9999, A8 AS nb_communes_10000_plus, A9 AS nb_villes, A10 AS pct_urbain, A11 AS salaire_moyen, CAST(NULLIF(A12, '?') AS DOUBLE) AS chomage_1995, A13 AS chomage_1996, A14 AS entrepreneurs_pour_1000, CAST(NULLIF(A15, '?') AS BIGINT) AS crimes_1995, A16 AS crimes_1996 FROM district")

con.execute("CREATE OR REPLACE TABLE loan_clean AS SELECT loan_id, account_id, CAST(strptime('19' || CAST(date AS VARCHAR), '%Y%m%d') AS DATE) AS loan_date, amount, duration, payments, status, CASE WHEN status IN ('B' , 'D') THEN 1 ELSE 0 END AS is_default FROM loan")

con.execute("CREATE OR REPLACE TABLE client_clean AS WITH c AS (SELECT *, CAST(birth_number AS VARCHAR) AS b FROM client) SELECT client_id, district_id, CASE WHEN CAST(SUBSTR(b, 3, 2) AS INT) > 12 THEN 'F' ELSE 'M' END AS sexe, make_date(1900 + CAST(SUBSTR(b, 1, 2) AS INT), CAST(SUBSTR(b, 3, 2) AS INT) % 50, CAST(SUBSTR(b, 5, 2) AS INT)) AS date_naissance FROM c")

con.execute("CREATE OR REPLACE TABLE card_clean AS SELECT card_id, disp_id, type AS card_type, CAST(strptime('19' || SUBSTR(issued, 1, 6), '%Y%m%d') AS DATE) AS issued_date FROM card")

con.execute("CREATE OR REPLACE TABLE trans_clean AS SELECT trans_id, account_id, CAST(strptime('19' || CAST(date AS VARCHAR), '%Y%m%d') AS DATE) AS trans_date, type, operation, amount, balance, NULLIF(TRIM(k_symbol), '') AS k_symbol, bank, account AS account_partner FROM trans")

con.execute("CREATE OR REPLACE VIEW loan_enriched AS SELECT l.loan_id, l.account_id, l.loan_date, l.amount, l.duration, l.payments, l.status, l.is_default, c.client_id, c.sexe, c.date_naissance, date_sub('year', c.date_naissance, l.loan_date) AS age_au_pret, di.district_name, di.region, di.salaire_moyen, di.chomage_1995, di.pct_urbain FROM loan_clean l JOIN disp d ON d.account_id = l.account_id AND d.type = 'OWNER' JOIN client_clean c ON c.client_id = d.client_id JOIN district_clean di ON di.district_id = c.district_id")

for table in ["district_clean", "loan_clean", "client_clean", "card_clean", "trans_clean", "loan_enriched"]:
    nb = con.sql(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
    print(f"{table} : {nb} lignes")

con.close()