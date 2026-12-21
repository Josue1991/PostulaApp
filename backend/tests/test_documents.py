from io import BytesIO

from docx import Document
from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_docx_text_can_be_extracted() -> None:
    document = Document()
    document.add_paragraph("Experiencia con Python y FastAPI")
    stream = BytesIO()
    document.save(stream)
    stream.seek(0)

    response = client.post(
        "/api/v1/documents/extract",
        files={
            "file": (
                "cv.docx",
                stream.getvalue(),
                "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
            )
        },
    )

    assert response.status_code == 200
    assert "Python" in response.json()["text"]
