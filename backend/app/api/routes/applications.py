from io import BytesIO
from datetime import datetime, timezone
from typing import Any

from docx import Document
from fastapi import APIRouter, HTTPException
from fastapi.responses import Response
from pydantic import BaseModel

from app.db import list_applications, save_application, update_application
from app.schemas.application import JobApplication

router = APIRouter(prefix="/api/v1/applications", tags=["applications"])


class GeneratedCvRequest(BaseModel):
    draft: dict[str, Any]


def _find_application(application_id: int) -> JobApplication:
    application = next(
        (
            item
            for item in list_applications()
            if item.id == application_id
        ),
        None,
    )
    if application is None:
        raise HTTPException(status_code=404, detail="Postulación no encontrada")
    if application.generated_cv is None:
        raise HTTPException(status_code=409, detail="Primero aprueba un CV generado")
    return application


@router.get("", response_model=list[JobApplication])
def get_applications() -> list[JobApplication]:
    return list_applications()


@router.post("", response_model=JobApplication, status_code=201)
def create_application(application: JobApplication) -> JobApplication:
    if application.applied_at is None:
        application.applied_at = datetime.now(timezone.utc)
    return save_application(application)


@router.patch("/{application_id}/status", response_model=JobApplication)
def update_application_status(
    application_id: int,
    status: str,
) -> JobApplication:
    application = next(
        (
            item
            for item in list_applications()
            if item.id == application_id
        ),
        None,
    )
    if application is None:
        raise HTTPException(status_code=404, detail="Postulación no encontrada")
    try:
        application.status = status  # type: ignore[assignment]
        return update_application(application)
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error


@router.patch("/{application_id}/generated", response_model=JobApplication)
def save_generated_cv(
    application_id: int,
    request: GeneratedCvRequest,
) -> JobApplication:
    application = next(
        (
            item
            for item in list_applications()
            if item.id == application_id
        ),
        None,
    )
    if application is None:
        raise HTTPException(status_code=404, detail="Postulación no encontrada")
    generated_at = datetime.now(timezone.utc)
    application.generated_cv = request.draft
    application.generated_at = generated_at
    application.generated_versions.append(
        {
            "generated_at": generated_at.isoformat(),
            "draft": request.draft,
        }
    )
    return update_application(application)


def _draft_lines(application: JobApplication) -> list[str]:
    draft = application.generated_cv or {}
    skills = draft.get("skills", [])
    skill_names = [
        item.get("name", "") if isinstance(item, dict) else str(item)
        for item in skills
    ]
    lines = [
        str(draft.get("headline") or ""),
        str(draft.get("summary") or ""),
        "Habilidades: " + ", ".join(name for name in skill_names if name),
        "Cover letter",
        str(draft.get("cover_letter") or ""),
    ]
    for experience in draft.get("experiences", []):
        if isinstance(experience, dict):
            lines.append(
                f"{experience.get('role', '')} - {experience.get('company', '')}"
            )
            lines.append(str(experience.get("description") or ""))
    return [line for line in lines if line.strip()]


@router.get("/{application_id}/export/pdf")
def export_application_pdf(application_id: int) -> Response:
    try:
        from reportlab.lib.pagesizes import A4
        from reportlab.pdfgen import canvas
    except ImportError as error:
        raise HTTPException(
            status_code=503,
            detail="Falta reportlab. Ejecuta pip install -r requirements.txt",
        ) from error
    application = _find_application(application_id)
    output = BytesIO()
    document = canvas.Canvas(output, pagesize=A4)
    _width, height = A4
    y = height - 60
    document.setFont("Helvetica-Bold", 16)
    document.drawString(50, y, application.title[:90])
    y -= 24
    document.setFont("Helvetica", 11)
    document.drawString(50, y, application.company[:90])
    y -= 32
    for line in _draft_lines(application):
        for chunk in [line[index:index + 105] for index in range(0, len(line), 105)]:
            if y < 50:
                document.showPage()
                document.setFont("Helvetica", 10)
                y = height - 50
            document.drawString(50, y, chunk)
            y -= 16
        y -= 6
    document.save()
    return Response(
        content=output.getvalue(),
        media_type="application/pdf",
        headers={
            "Content-Disposition": f'attachment; filename="cv_{application.id}.pdf"',
        },
    )


@router.get("/{application_id}/export/docx")
def export_application_docx(application_id: int) -> Response:
    application = _find_application(application_id)
    document = Document()
    document.add_heading(application.title, level=0)
    document.add_paragraph(application.company)
    for line in _draft_lines(application):
        document.add_paragraph(line)
    output = BytesIO()
    document.save(output)
    return Response(
        content=output.getvalue(),
        media_type=(
            "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
        ),
        headers={
            "Content-Disposition": f'attachment; filename="cv_{application.id}.docx"',
        },
    )
