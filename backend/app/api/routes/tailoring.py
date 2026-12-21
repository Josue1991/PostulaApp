import re

from fastapi import APIRouter

from app.schemas.tailoring import TailoredResume, TailoringRequest


router = APIRouter(prefix="/api/v1/tailoring", tags=["tailoring"])


def _tokens(value: str) -> set[str]:
    return {token for token in re.findall(r"[a-zA-Z0-9+#.-]+", value.lower()) if len(token) > 2}


@router.post("/generate", response_model=TailoredResume)
def generate_tailored_resume(request: TailoringRequest) -> TailoredResume:
    """Genera una propuesta trazable reordenando información existente."""
    job_tokens = _tokens(request.job_description)
    profile_skills = request.profile.skills
    matching_skills = [skill for skill in profile_skills if _tokens(skill.name) & job_tokens]
    other_skills = [skill for skill in profile_skills if skill not in matching_skills]

    def relevance(experience: object) -> int:
        role = getattr(experience, "role", "")
        description = getattr(experience, "description", "")
        return len(_tokens(f"{role} {description}") & job_tokens)

    experiences = sorted(request.profile.experiences, key=relevance, reverse=True)
    warnings = [
        "Propuesta generada únicamente con información del perfil original.",
        "Revisa y aprueba el contenido antes de utilizarlo.",
    ]
    if request.language == 'en':
        warnings.append(
            "La traducción al inglés aún requiere revisión o un proveedor de traducción.",
        )

    return TailoredResume(
        headline=request.profile.headline,
        summary=request.profile.summary,
        skills=matching_skills + other_skills,
        experiences=experiences,
        warnings=warnings,
    )
