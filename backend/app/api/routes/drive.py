from fastapi import APIRouter, HTTPException, Query
from fastapi.responses import HTMLResponse, RedirectResponse
from pydantic import BaseModel

from app.db import list_applications, update_application
from app.services.google_drive import (
    CLIENT_SECRET_PATH,
    complete_authorization,
    get_authorization_url,
    is_authorized,
    upload_files,
)

router = APIRouter(
    prefix="/api/v1/integrations/google-drive",
    tags=["google-drive"],
)


class DriveUploadRequest(BaseModel):
    application_id: int | None = None
    files: list[dict[str, str]]


@router.get("/status")
def drive_status() -> dict[str, bool]:
    return {"configured": CLIENT_SECRET_PATH.exists(), "authorized": is_authorized()}


@router.get("/authorize")
def authorize_drive() -> RedirectResponse:
    if not CLIENT_SECRET_PATH.exists():
        raise HTTPException(status_code=503, detail="Falta google-oauth-client.json")
    return RedirectResponse(get_authorization_url())


@router.get("/callback", response_class=HTMLResponse)
def drive_callback(
    code: str | None = Query(default=None),
    state: str | None = Query(default=None),
    error: str | None = Query(default=None),
) -> HTMLResponse:
    if error:
        return HTMLResponse(f"Autorización cancelada: {error}", status_code=400)
    if not code:
        return HTMLResponse("No se recibió el código de autorización", status_code=400)
    try:
        complete_authorization(code, state)
    except Exception as exception:
        return HTMLResponse(f"No se pudo completar la autorización: {exception}", status_code=500)
    return HTMLResponse(
        "<h2>Google Drive conectado</h2>"
        "<p>Puedes cerrar esta ventana y volver a AI CV Tailor.</p>"
    )


@router.post("/upload")
def upload_to_drive(request: DriveUploadRequest) -> dict[str, object]:
    if not is_authorized():
        raise HTTPException(status_code=401, detail="Google Drive no está autorizado")
    try:
        uploaded = upload_files(request.files)
        if request.application_id is not None:
            application = next(
                (
                    item
                    for item in list_applications()
                    if item.id == request.application_id
                ),
                None,
            )
            if application is None:
                raise HTTPException(status_code=404, detail="Postulación no encontrada")
            for file in uploaded:
                if file["name"].endswith(".pdf"):
                    application.cv_document = file["url"]
                if file["name"].endswith(".docx"):
                    application.resume_document = file["url"]
            update_application(application)
        return {"files": uploaded}
    except Exception as exception:
        raise HTTPException(status_code=502, detail=str(exception)) from exception
