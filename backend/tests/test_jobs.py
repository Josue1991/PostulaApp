from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_job_offer_can_be_created() -> None:
    response = client.post(
        "/api/v1/jobs",
        json={
            "company": "Acme",
            "title": "Backend Engineer",
            "description": "Construir APIs con Python y FastAPI para el producto.",
        },
    )

    assert response.status_code == 201
    assert response.json()["company"] == "Acme"
