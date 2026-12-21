from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_matching_returns_matches_and_gaps() -> None:
    response = client.post(
        "/api/v1/analysis/match",
        json={
            "profile": {
                "full_name": "Ada Lovelace",
                "email": "ada@example.com",
                "skills": ["Python", "FastAPI"],
            },
            "job_description": "Buscamos Python, FastAPI y Docker para construir APIs.",
        },
    )

    assert response.status_code == 200
    assert "python" in response.json()["matches"]
    assert "docker" in response.json()["gaps"]
    assert 0 <= response.json()["score"] <= 100
