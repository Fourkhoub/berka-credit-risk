# Analyse du risque de crédit : jeu de données Berka

![tests](https://github.com/Fourkhoub/berka-credit-risk/actions/workflows/tests.yml/badge.svg)

Projet de bout en bout : base DuckDB, SQL, tests statistiques, modèle de scoring, dashboard Power BI et API de scoring conteneurisée, pour répondre à une question de banque : **quels profils de clients présentent le plus de risque de défaut ?**

![Dashboard](docs/Berka_Dashboard.png)

## Résultats

- 682 prêts, 76 défauts (11,1 %, statut B ou D).
- **Découvert avant le prêt** : 27 prêts sur 27 en défaut (36 % des défauts).
- **Taux d'effort observé** : 4,8 % de défaut dans le tiers le plus léger, 17,6 % dans le plus lourd (p corrigée = 0,0007).
- **Montant** : les prêts de 200 k et plus font 27 % des prêts et 46 % des défauts, mais l'effet passe surtout par le taux d'effort.
- **Âge, sexe, région, durée, contexte du district** : aucun effet démontré.
- **Scoring** (règle du découvert, plus régression logistique) : 158 prêts signalés sur 682 repèrent 47 défauts sur 76 (62 %). AUC d'environ 0,67 en validation croisée.

Les recommandations chiffrées et les limites sont dans [`docs/synthese.md`](docs/synthese.md).

## Données

Jeu de données Berka (banque tchèque, 1993-1998) : 8 tables (`account`, `card`, `client`, `disp`, `district`, `loan`, `order`, `trans`), environ 1 million de transactions. Les fichiers CSV ne sont pas versionnés : à placer dans `data/raw/` (séparateur `;`).

## Méthode

1. **Chargement** (`src/load_data.py`) : les 8 CSV dans DuckDB.
2. **Nettoyage** (`src/clean_data.py`) : dates AAMMJJ converties, sexe et âge décodés depuis `birth_number`, valeurs `?` traitées, tables `*_clean` et vue `loan_enriched` (une ligne par prêt). Décisions détaillées dans [`docs/cleaning_log.md`](docs/cleaning_log.md).
3. **Indicateurs** (`sql/01` à `05`, lancés avec `src/run_sql.py`) : taux de défaut par âge, sexe, montant, durée, région, contexte du district, soldes et flux avant le prêt, taux d'effort.
4. **Tests** (`notebooks/01_test_statistiques.ipynb`) : khi-deux, Fisher, correction de Bonferroni sur 9 variables.
5. **Scoring** (`notebooks/02_scoring.ipynb`) : régression logistique (statsmodels) et validation croisée (scikit-learn).
6. **Dashboard** (`powerbi/berka_dashboard.pbix`) : alimenté par `data/processed/loans_scored.csv`.
7. **API** (`src/train_model.py`, `api/`, `tests/`, `Dockerfile`) : modèle sauvegardé, exposé par FastAPI, testé et conteneurisé.

### Point d'attention : fuite de données

Un solde négatif à n'importe quel moment coïncide exactement avec les 76 défauts : c'est la conséquence du défaut, pas sa cause. Tous les indicateurs de soldes et de flux n'utilisent donc que les transactions **antérieures** au prêt.

## API de scoring

Le modèle (règle du découvert, puis régression logistique sur le taux d'effort, le montant et le solde moyen) est exposé par une API FastAPI, conteneurisée avec Docker et testée automatiquement par GitHub Actions.

```powershell
python src\train_model.py                 # entraîne et sauvegarde models/scoring.joblib
docker build -t berka-scoring .
docker run -p 8000:8000 berka-scoring     # documentation interactive : http://127.0.0.1:8000/docs
```

Exemple d'appel :

```powershell
Invoke-RestMethod -Uri http://127.0.0.1:8000/score -Method Post -ContentType "application/json" -Body '{"amount":150000,"payments":4000,"entrees_mensuelles":15000,"solde_moyen":30000,"solde_min":500}'
```

Réponse : `{"score": 0.0922, "alerte": true, "motif": "Score supérieur au seuil d'alerte", "taux_effort": 26.7}`.

- Un solde négatif avant le prêt déclenche une alerte immédiate (score de 1,0).
- Les données invalides (montant négatif, champ manquant) sont refusées avec une erreur 422.
- 6 tests (`pytest`) sont lancés à chaque `git push`, et l'image Docker est construite pour vérifier qu'elle fonctionne.

**Limites de l'API** : projet de démonstration. Le modèle est entraîné sur 655 prêts de 1993-1998 (AUC d'environ 0,67), sans suivi de dérive ni réentraînement. Il ne doit pas servir à de vraies décisions de crédit.

## Reproduire

```powershell
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
python src\load_data.py
python src\clean_data.py
python src\run_sql.py sql\01_taux_defaut.sql
python src\train_model.py
python -m pytest -v
jupyter lab
```

## Limites

Petit échantillon (76 défauts), données de 1993 à 1998, taux d'effort limité à ce que l'on voit sur le compte, règle du découvert établie sur toutes les données, modèle modeste. Détails dans la synthèse.

## Outils

Python, DuckDB, SQL, pandas, SciPy, statsmodels, scikit-learn, Jupyter, Power BI, FastAPI, Docker, pytest, GitHub Actions, Git.