import re

from fastapi import APIRouter

from app.schemas.matching import MatchRequest, MatchResponse


router = APIRouter(prefix="/api/v1/analysis", tags=["analysis"])


def _tokens(value: str) -> set[str]:
    return {token for token in re.findall(r"[a-zA-Z0-9+#.-]+", value.lower()) if len(token) > 2}


@router.post("/match", response_model=MatchResponse)
def match_profile(request: MatchRequest) -> MatchResponse:
    job_tokens = _tokens(request.job_description)
    profile_tokens = _tokens(
        " ".join(skill.name for skill in request.profile.skills)
        + " "
        + " ".join(experience.description for experience in request.profile.experiences)
        + " "
        + " ".join(experience.role for experience in request.profile.experiences)
    )
    relevant_job_tokens = {token for token in job_tokens if token in profile_tokens or token in {
        "python", "fastapi", "java", "javascript", "typescript", "flutter", "dart",
        "react", "angular", "sql", "docker", "aws", "azure", "api", "backend",
    }}
    matches = sorted(relevant_job_tokens & profile_tokens)
    gaps = sorted(relevant_job_tokens - profile_tokens)
    score = round((len(matches) / len(relevant_job_tokens)) * 100) if relevant_job_tokens else 0
    return MatchResponse(
        score=score,
        matches=matches,
        gaps=gaps,
        explanation=(
            "Estimación basada en coincidencias de palabras clave; "
            "no representa una puntuación oficial de un ATS."
        ),
    )
