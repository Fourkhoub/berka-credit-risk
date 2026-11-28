import duckdb
from pathlib import Path

RAW = Path("data/raw")
TABLES =["account", "card", "client","disp", "district","loan", "order", "trans"]


con= duckdb.connect("berka.duckdb")


for table in TABLES:
      fichier = (RAW / f"{table}.csv").as_posix()
      con.execute(f"CREATE OR REPLACE TABLE \"{table}\" AS SELECT * FROM read_csv('{fichier}', delim=';', header=true)")
      nb = con.sql(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
      print(f"{table} : {nb} lignes")

con.close()