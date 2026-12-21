from typing import Literal

from pydantic import BaseModel, Field

from app.schemas.profile import Experience, ProfessionalProfile, Skill


class TailoringRequest(BaseModel):
    profile: ProfessionalProfile
    job_description: str = Field(min_length=20)
    language: Literal['es', 'en'] = 'es'


class TailoredResume(BaseModel):
    headline: str | None
    summary: str | None
    skills: list[Skill]
    experiences: list[Experience]
    warnings: list[str]
