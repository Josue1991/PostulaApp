from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_job_analysis_extracts_technologies() -> None:
    response = client.post(
        "/api/v1/analysis/job",
        json={
            "description": "Desarrollar APIs con Python y FastAPI. Docker es obligatorio.",
        },
    )

    assert response.status_code == 200
    assert response.json()["technologies"] == ["python", "fastapi", "docker"]
    assert response.json()["mandatory_requirements"]
