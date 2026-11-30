import joblib
import numpy as np
import pandas as pd
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import StratifiedKFold, cross_val_predict
from sklearn.metrics import roc_auc_score

COLS = ["taux_effort", "montant_k", "solde_moyen_k"]

df = pd.read_csv("data/processed/features.csv").sort_values("loan_id").reset_index(drop=True)
base = df[df["decouvert_avant"] == 0].copy()
base["taux_effort"] = base["taux_effort"].clip(upper=100)
base["montant_k"] = base["amount"] / 1000
base["solde_moyen_k"] = base["solde_moyen"] / 1000

pipe = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
cv = StratifiedKFold(5, shuffle=True, random_state=42)
score_cv = cross_val_predict(pipe, base[COLS], base["is_default"], cv=cv, method="predict_proba")[:, 1]
auc = roc_auc_score(base["is_default"], score_cv)
seuil = float(np.quantile(score_cv, 0.80))

pipe.fit(base[COLS], base["is_default"])
joblib.dump({"modele": pipe, "colonnes": COLS, "seuil": seuil}, "models/scoring.joblib")
print(f"AUC en validation croisée : {auc:.3f} | seuil d'alerte : {seuil:.4f} | prêts : {len(base)}")