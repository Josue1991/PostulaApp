from pydantic import BaseModel, Field

from app.schemas.profile import ProfessionalProfile


class MatchRequest(BaseModel):
    profile: ProfessionalProfile
    job_description: str = Field(min_length=20)


class MatchResponse(BaseModel):
    score: int = Field(ge=0, le=100)
    matches: list[str]
    gaps: list[str]
    explanation: str
