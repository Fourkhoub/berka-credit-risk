from fastapi.testclient import TestClient

from api.main import app

client = TestClient(app)

PRET_NORMAL = {
    "amount": 150000,
    "payments": 4000,
    "entrees_mensuelles": 15000,
    "solde_moyen": 30000,
    "solde_min": 500,
}


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json() == {"statut": "ok"}


def test_taux_effort_calcule():
    r = client.post("/score", json=PRET_NORMAL)
    assert r.status_code == 200
    assert r.json()["taux_effort"] == 26.7


def test_decouvert_donne_alerte_immediate():
    r = client.post("/score", json={**PRET_NORMAL, "solde_min": -1000})
    data = r.json()
    assert r.status_code == 200
    assert data["alerte"] is True
    assert data["score"] == 1.0
    assert "Découvert" in data["motif"]


def test_score_augmente_avec_le_taux_effort():
    leger = client.post("/score", json={**PRET_NORMAL, "payments": 1500}).json()
    lourd = client.post("/score", json={**PRET_NORMAL, "payments": 9000}).json()
    assert lourd["score"] > leger["score"]


def test_montant_negatif_refuse():
    r = client.post("/score", json={**PRET_NORMAL, "amount": -5})
    assert r.status_code == 422


def test_champ_manquant_refuse():
    donnees = dict(PRET_NORMAL)
    del donnees["payments"]
    r = client.post("/score", json=donnees)
    assert r.status_code == 422