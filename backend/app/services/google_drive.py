import base64
import json
from io import BytesIO
from pathlib import Path
from typing import Any

try:
    from google.auth.transport.requests import Request
    from google.oauth2.credentials import Credentials
    from google_auth_oauthlib.flow import Flow
    from googleapiclient.discovery import build
    from googleapiclient.http import MediaIoBaseUpload
    GOOGLE_DRIVE_AVAILABLE = True
except ImportError:  # pragma: no cover - depende de la instalación local
    Request = Credentials = Flow = build = MediaIoBaseUpload = None
    GOOGLE_DRIVE_AVAILABLE = False

SCOPES = ["https://www.googleapis.com/auth/drive.file"]
BACKEND_ROOT = Path(__file__).resolve().parents[2]
CLIENT_SECRET_PATH = BACKEND_ROOT / "secrets" / "google-oauth-client.json"
TOKEN_PATH = BACKEND_ROOT / "secrets" / "google-drive-token.json"
REDIRECT_URI = "http://localhost:8000/api/v1/integrations/google-drive/callback"
_oauth_state: str | None = None


def _require_dependencies() -> None:
    if not GOOGLE_DRIVE_AVAILABLE:
        raise RuntimeError(
            "Faltan dependencias de Google Drive. Ejecuta pip install -r requirements.txt"
        )


def get_authorization_url() -> str:
    _require_dependencies()
    global _oauth_state
    flow = Flow.from_client_secrets_file(
        str(CLIENT_SECRET_PATH),
        scopes=SCOPES,
        redirect_uri=REDIRECT_URI,
    )
    url, _oauth_state = flow.authorization_url(
        access_type="offline",
        include_granted_scopes="true",
        prompt="consent",
    )
    return url


def complete_authorization(code: str, state: str | None = None) -> None:
    _require_dependencies()
    flow = Flow.from_client_secrets_file(
        str(CLIENT_SECRET_PATH),
        scopes=SCOPES,
        state=state or _oauth_state,
        redirect_uri=REDIRECT_URI,
    )
    flow.fetch_token(code=code)
    TOKEN_PATH.parent.mkdir(parents=True, exist_ok=True)
    TOKEN_PATH.write_text(flow.credentials.to_json(), encoding="utf-8")


def _credentials() -> Credentials:
    _require_dependencies()
    if not TOKEN_PATH.exists():
        raise RuntimeError("Google Drive no está autorizado")
    credentials = Credentials.from_authorized_user_file(str(TOKEN_PATH), SCOPES)
    if credentials.expired and credentials.refresh_token:
        credentials.refresh(Request())
        TOKEN_PATH.write_text(credentials.to_json(), encoding="utf-8")
    return credentials


def is_authorized() -> bool:
    return TOKEN_PATH.exists()


def upload_files(files: list[dict[str, Any]]) -> list[dict[str, str]]:
    service = build("drive", "v3", credentials=_credentials())
    folder_query = (
        "name = 'AI CV Tailor' and mimeType = "
        "'application/vnd.google-apps.folder' and trashed = false"
    )
    folders = service.files().list(q=folder_query, spaces="drive").execute().get(
        "files", [],
    )
    if folders:
        folder_id = folders[0]["id"]
    else:
        folder = service.files().create(
            body={
                "name": "AI CV Tailor",
                "mimeType": "application/vnd.google-apps.folder",
            },
            fields="id",
        ).execute()
        folder_id = folder["id"]

    uploaded: list[dict[str, str]] = []
    for item in files:
        media = MediaIoBaseUpload(
            BytesIO(base64.b64decode(item["content_base64"])),
            mimetype=item["mime_type"],
            resumable=False,
        )
        result = service.files().create(
            body={"name": item["filename"], "parents": [folder_id]},
            media_body=media,
            fields="id,webViewLink,name",
        ).execute()
        uploaded.append(
            {
                "id": result["id"],
                "name": result.get("name", item["filename"]),
                "url": result.get("webViewLink", ""),
            }
        )
    return uploaded
