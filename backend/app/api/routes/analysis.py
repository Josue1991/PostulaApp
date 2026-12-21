import re

from fastapi import APIRouter

from app.schemas.analysis import JobAnalysisRequest, JobAnalysisResponse


router = APIRouter(prefix="/api/v1/analysis", tags=["analysis"])

_TECHNOLOGIES = (
    "python", "fastapi", "django", "java", ".net", "c#", "javascript",
    "typescript", "flutter", "dart", "react", "angular", "sql", "postgresql",
    "mysql", "mongodb", "docker", "kubernetes", "aws", "azure", "git",
)


@router.post("/job", response_model=JobAnalysisResponse)
def analyze_job(request: JobAnalysisRequest) -> JobAnalysisResponse:
    text = request.description.strip()
    normalized = text.lower()
    technologies = [technology for technology in _TECHNOLOGIES if technology in normalized]
    sentences = [sentence.strip() for sentence in re.split(r"[.!?\n]+", text) if sentence.strip()]
    responsibility_markers = ("desarroll", "implementar", "diseñ", "mantener", "crear", "lider")
    responsibilities = [
        sentence for sentence in sentences
        if any(marker in sentence.lower() for marker in responsibility_markers)
    ][:10]
    mandatory = [sentence for sentence in sentences if "obligatorio" in sentence.lower() or "requerido" in sentence.lower()][:10]
    desirable = [sentence for sentence in sentences if "deseable" in sentence.lower() or "plus" in sentence.lower()][:10]
    keywords = technologies + [word for word in ("api", "backend", "frontend", "cloud", "testing", "agile") if word in normalized]
    return JobAnalysisResponse(
        technologies=technologies,
        keywords=list(dict.fromkeys(keywords)),
        responsibilities=responsibilities,
        mandatory_requirements=mandatory,
        desirable_requirements=desirable,
    )
