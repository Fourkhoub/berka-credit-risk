import duckdb

con = duckdb.connect("berka.duckdb")

con.execute("CREATE OR REPLACE TABLE district_clean AS SELECT A1 AS district_id, A2 AS district_name, A3 AS region, A4 AS nb_habitants, A5 AS nb_communes_moins_500, A6 AS nb_communes_500_1999, A7 AS nb_communes_2000_9999, A8 AS nb_communes_10000_plus, A9 AS nb_villes, A10 AS pct_urbain, A11 AS salaire_moyen, CAST(NULLIF(A12, '?') AS DOUBLE) AS chomage_1995, A13 AS chomage_1996, A14 AS entrepreneurs_pour_1000, CAST(NULLIF(A15, '?') AS BIGINT) AS crimes_1995, A16 AS crimes_1996 FROM district")

con.execute("CREATE OR REPLACE TABLE loan_clean AS SELECT loan_id, account_id, CAST(strptime('19' || CAST(date AS VARCHAR), '%Y%m%d') AS DATE) AS loan_date, amount, duration, payments, status, CASE WHEN status IN ('B' , 'D') THEN 1 ELSE 0 END AS is_default FROM loan")

for table in ["district_clean", "loan_clean"]:
    nb = con.sql(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
    print(f"{table} : {nb} lignes")

con.close()