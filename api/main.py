from pathlib import Path

import joblib
import pandas as pd
from fastapi import FastAPI
from pydantic import BaseModel, Field

CHEMIN_MODELE = Path(__file__).resolve().parent.parent / "models" / "scoring.joblib"
artefact = joblib.load(CHEMIN_MODELE)
modele = artefact["modele"]
COLONNES = artefact["colonnes"]
SEUIL = artefact["seuil"]

app = FastAPI(title="Scoring du risque de crédit (Berka)", version="1.0")


class Pret(BaseModel):
    amount: float = Field(gt=0, description="Montant du prêt (CZK)")
    payments: float = Field(gt=0, description="Mensualité (CZK)")
    entrees_mensuelles: float = Field(gt=0, description="Entrées mensuelles moyennes sur le compte avant le prêt (CZK)")
    solde_moyen: float = Field(description="Solde moyen du compte avant le prêt (CZK)")
    solde_min: float = Field(description="Solde le plus bas du compte avant le prêt (CZK)")


class Resultat(BaseModel):
    score: float
    alerte: bool
    motif: str
    taux_effort: float


@app.get("/health")
def health():
    return {"statut": "ok"}


@app.post("/score", response_model=Resultat)
def score(pret: Pret):
    taux_effort = min(100 * pret.payments / pret.entrees_mensuelles, 100.0)

    if pret.solde_min < 0:
        return Resultat(score=1.0, alerte=True, motif="Découvert avant le prêt",
                        taux_effort=round(taux_effort, 1))

    x = pd.DataFrame([{
        "taux_effort": taux_effort,
        "montant_k": pret.amount / 1000,
        "solde_moyen_k": pret.solde_moyen / 1000,
    }])[COLONNES]
    proba = float(modele.predict_proba(x)[0, 1])
    alerte = proba >= SEUIL
    motif = "Score supérieur au seuil d'alerte" if alerte else "Score sous le seuil d'alerte"
    return Resultat(score=round(proba, 4), alerte=alerte, motif=motif,
                    taux_effort=round(taux_effort, 1))