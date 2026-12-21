from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_tailoring_reorders_existing_profile_data() -> None:
    response = client.post(
        "/api/v1/tailoring/generate",
        json={
            "profile": {
                "full_name": "Ada Lovelace",
                "email": "ada@example.com",
                "skills": ["Git", "Python", "FastAPI"],
                "experiences": [
                    {
                        "company": "Acme",
                        "role": "Backend Engineer",
                        "start_date": "2020",
                        "description": "Python APIs",
                    }
                ],
            },
            "job_description": "Buscamos Python y FastAPI para backend.",
        },
    )

    assert response.status_code == 200
    assert [skill["name"] for skill in response.json()["skills"][:2]] == ["Python", "FastAPI"]
    assert response.json()["warnings"]
