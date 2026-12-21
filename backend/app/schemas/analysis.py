from pydantic import BaseModel, Field


class JobAnalysisRequest(BaseModel):
    description: str = Field(min_length=20)


class JobAnalysisResponse(BaseModel):
    technologies: list[str]
    keywords: list[str]
    responsibilities: list[str]
    mandatory_requirements: list[str]
    desirable_requirements: list[str]
