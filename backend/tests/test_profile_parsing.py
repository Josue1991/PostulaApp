from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_profile_draft_is_extracted_from_text() -> None:
    response = client.post(
        "/api/v1/documents/parse-profile",
        json={
            "text": "Ada Lovelace\nada@example.com\n+57 300 123 4567\nPerfil: Software Engineer\nPython FastAPI\n\nExperiencia laboral\nAcme | Backend Engineer | 2020-2023\n- Construcción de APIs\n- Pruebas automatizadas\n\nEducación\nUniversidad Nacional | Ingeniería de Sistemas\n\nCertificaciones\n- Azure Fundamentals\n- Scrum Foundation"
        },
    )

    assert response.status_code == 200
    assert response.json()["full_name"] == "Ada Lovelace"
    assert response.json()["email"] == "ada@example.com"
    assert "python" in [skill["name"] for skill in response.json()["skills"]]
    assert response.json()["experiences"][0]["company"] == "Acme"
    assert len(response.json()["experiences"]) == 1
    assert "Pruebas automatizadas" in response.json()["experiences"][0]["description"]
    assert response.json()["education"][0]["institution"] == "Universidad Nacional"
    assert response.json()["certifications"] == ["Azure Fundamentals", "Scrum Foundation"]
