import sys
import duckdb

con = duckdb.connect("berka.duckdb", read_only=True)

texte = open(sys.argv[1], encoding="utf-8").read()


for requete in texte.split(";"):
    if requete.strip():
        print("-" * 60)
        print(requete.strip().splitlines()[0])
        con.sql(requete).show(max_rows=50)

con.close()