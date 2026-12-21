from io import BytesIO
from pathlib import Path
import re

import fitz
from docx import Document
from fastapi import APIRouter, File, HTTPException, UploadFile
try:
    import pytesseract
    from PIL import Image
except ImportError:  # pragma: no cover - depende del entorno local de OCR
    pytesseract = None
    Image = None

from app.schemas.document import ExtractedDocument, ProfileParseRequest
from app.schemas.profile import ProfileDraft, Skill


router = APIRouter(prefix="/api/v1/documents", tags=["documents"])
MAX_FILE_SIZE = 10 * 1024 * 1024
IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".bmp", ".tiff"}
_SKILLS = ("python", "fastapi", "java", "c#", ".net", "javascript", "typescript", "flutter", "dart", "react", "angular", "sql", "docker", "kubernetes", "aws", "azure", "git")
_SECTION_HEADERS = ("experiencia", "experiencias", "trayectoria", "educación", "educacion", "formación", "formacion", "academic", "education", "habilidades", "certificaciones", "certificados", "certifications", "idiomas")


def _is_section_header(line: str, names: tuple[str, ...] = _SECTION_HEADERS) -> bool:
    normalized = line.strip().lower().strip(" :.-")
    return len(normalized) <= 60 and any(normalized.startswith(name) for name in names)


@router.post("/extract", response_model=ExtractedDocument)
async def extract_document(file: UploadFile = File(...)) -> ExtractedDocument:
    extension = Path(file.filename or "").suffix.lower()
    if extension not in {".pdf", ".docx"}:
        raise HTTPException(status_code=415, detail="Solo se aceptan archivos PDF o DOCX")
    content = await file.read()
    if len(content) > MAX_FILE_SIZE:
        raise HTTPException(status_code=413, detail="El archivo supera el límite de 10 MB")

    if extension == ".pdf":
        with fitz.open(stream=content, filetype="pdf") as document:
            text = "\n".join(page.get_text() for page in document).strip()
    else:
        document = Document(BytesIO(content))
        text = "\n".join(paragraph.text for paragraph in document.paragraphs).strip()

    return ExtractedDocument(
        filename=file.filename or "documento",
        content_type=file.content_type,
        characters=len(text),
        text=text,
    )


@router.post("/extract-image", response_model=ExtractedDocument)
async def extract_image(file: UploadFile = File(...)) -> ExtractedDocument:
    extension = Path(file.filename or "").suffix.lower()
    if extension not in IMAGE_EXTENSIONS:
        raise HTTPException(
            status_code=415,
            detail="Solo se aceptan imágenes PNG, JPG, JPEG, WEBP, BMP o TIFF",
        )
    if pytesseract is None or Image is None:
        raise HTTPException(
            status_code=503,
            detail="OCR no está instalado en el entorno del backend",
        )
    content = await file.read()
    if len(content) > MAX_FILE_SIZE:
        raise HTTPException(status_code=413, detail="El archivo supera el límite de 10 MB")
    try:
        image = Image.open(BytesIO(content))
        text = pytesseract.image_to_string(image, lang="spa+eng").strip()
    except Exception as error:
        raise HTTPException(status_code=422, detail="No se pudo procesar la imagen") from error
    return ExtractedDocument(
        filename=file.filename or "imagen",
        content_type=file.content_type,
        characters=len(text),
        text=text,
    )


@router.post("/parse-profile", response_model=ProfileDraft)
def parse_profile(request: ProfileParseRequest) -> ProfileDraft:
    """Construye un borrador revisable a partir del texto extraído."""
    text = request.text
    lines = [line.strip() for line in text.splitlines() if line.strip()]
    email_match = re.search(r"[\w.+-]+@[\w-]+\.[\w.-]+", text)
    phone_match = re.search(r"(?:\+?\d[\d ()-]{7,}\d)", text)
    name = next(
        (line for line in lines[:8] if "@" not in line and not any(char.isdigit() for char in line)),
        None,
    )
    skills = [skill for skill in _SKILLS if skill in text.lower()]
    summary = next(
        (line for line in lines if line.lower().startswith(("perfil:", "resumen:"))),
        None,
    )
    experiences = _parse_experience_section(text)
    education = _parse_education_section(text)
    certifications = _parse_certifications_section(text)
    return ProfileDraft(
        full_name=name,
        email=email_match.group(0) if email_match else None,
        phone=phone_match.group(0).strip() if phone_match else None,
        summary=summary.split(":", 1)[1].strip() if summary and ":" in summary else summary,
        skills=[Skill(name=skill) for skill in skills],
        certifications=certifications,
        experiences=experiences,
        education=education,
    )


def _section_blocks(text: str, names: tuple[str, ...]) -> list[list[str]]:
    lines = text.splitlines()
    start = next(
        (index for index, line in enumerate(lines)
         if _is_section_header(line, names)),
        None,
    )
    if start is None:
        return []
    section_lines: list[str] = []
    for line in lines[start + 1:]:
        if _is_section_header(line):
            break
        section_lines.append(line.strip())
    blocks: list[list[str]] = []
    current: list[str] = []
    current_has_date = False
    for line in section_lines:
        if not line:
            continue
        has_date = bool(re.search(r"(?:19|20)\d{2}", line))
        # Una nueva fecha marca otra experiencia. Los guiones y viñetas
        # normalmente son tareas de la experiencia actual.
        if current and has_date and current_has_date:
            blocks.append(current)
            current = []
        current.append(line)
        current_has_date = current_has_date or has_date
    if current:
        blocks.append(current)
    return blocks


def _split_entry(block: list[str]) -> tuple[str, str, str, str, str | None]:
    joined = " ".join(block)
    date_match = re.search(r"((?:19|20)\d{2})\s*(?:-|a|–)\s*((?:19|20)\d{2}|actualidad|presente)?", joined, re.IGNORECASE)
    start_date = date_match.group(1) if date_match else "No indicado"
    end_date = date_match.group(2) if date_match and date_match.group(2) else None
    values = [
        re.sub(r"\(?\s*(?:19|20)\d{2}.*?\)?", "", line).strip(" -|,()")
        for line in block
    ]
    values = [value for value in values if value]
    clean_first = values[0] if values else ""
    parts = re.split(r"\s+[|•]\s+|\s+-\s+", clean_first, maxsplit=1)
    if len(parts) == 2:
        first_value, second_value = parts
    else:
        first_value = clean_first
        second_value = values[1] if len(values) > 1 else clean_first
    description = " ".join(values[2:] if len(parts) == 1 else values[1:])
    return first_value, second_value, description, start_date, end_date


def _parse_experience_section(text: str) -> list[dict[str, str | None]]:
    entries = []
    for block in _section_blocks(text, ("experiencia", "experiencias")):
        company, role, description, start_date, end_date = _split_entry(block)
        if company:
            entries.append({"company": company, "role": role, "start_date": start_date, "end_date": end_date, "description": description})
    return entries


def _parse_education_section(text: str) -> list[dict[str, str | None]]:
    entries = []
    for block in _section_blocks(text, ("educación", "educacion", "formación", "formacion")):
        institution, degree, _description, start_date, end_date = _split_entry(block)
        if institution:
            entries.append({"institution": institution, "degree": degree, "start_date": start_date, "end_date": end_date})
    return entries


def _parse_certifications_section(text: str) -> list[str]:
    lines = text.splitlines()
    start = next(
        (index for index, line in enumerate(lines)
         if _is_section_header(line, ("certificaciones", "certificados", "certifications"))),
        None,
    )
    if start is None:
        return []
    certifications: list[str] = []
    for line in lines[start + 1:]:
        if _is_section_header(line):
            break
        value = line.strip().lstrip("-•* ").strip()
        if value:
            certifications.append(value)
    return certifications
