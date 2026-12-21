from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_profile_can_be_saved_and_read() -> None:
    profile = {
        "full_name": "Ada Lovelace",
        "email": "ada@example.com",
        "headline": "Software Engineer",
        "skills": ["Python", "FastAPI"],
        "experiences": [],
        "education": [],
    }

    save_response = client.put("/api/v1/profile", json=profile)
    read_response = client.get("/api/v1/profile")

    assert save_response.status_code == 200
    assert read_response.status_code == 200
    saved = read_response.json()
    assert saved["full_name"] == profile["full_name"]
    assert [skill["name"] for skill in saved["skills"]] == ["Python", "FastAPI"]


def test_profile_rejects_unknown_fields() -> None:
    response = client.put(
        "/api/v1/profile",
        json={
            "full_name": "Ada Lovelace",
            "email": "ada@example.com",
            "unknown": "not allowed",
        },
    )

    assert response.status_code == 422


def test_legacy_skill_strings_are_normalized() -> None:
    response = client.put(
        "/api/v1/profile",
        json={
            "full_name": "Ada Lovelace",
            "email": "ada@example.com",
            "skills": ["Python"],
        },
    )

    assert response.status_code == 200
    assert response.json()["skills"][0]["name"] == "Python"
    assert response.json()["skills"][0]["level"] == "No especificado"
