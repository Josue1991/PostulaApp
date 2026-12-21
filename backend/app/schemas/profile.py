from enum import Enum

from pydantic import BaseModel, ConfigDict, Field, field_validator


class Experience(BaseModel):
    model_config = ConfigDict(extra="forbid")

    company: str = Field(min_length=1)
    role: str = Field(min_length=1)
    start_date: str = Field(min_length=4)
    end_date: str | None = None
    description: str = ""


class Education(BaseModel):
    model_config = ConfigDict(extra="forbid")

    institution: str = Field(min_length=1)
    degree: str = Field(min_length=1)
    start_date: str | None = None
    end_date: str | None = None


class SkillLevel(str, Enum):
    basic = "Básico"
    intermediate = "Intermedio"
    advanced = "Avanzado"
    expert = "Experto"
    unspecified = "No especificado"


class Skill(BaseModel):
    model_config = ConfigDict(extra="forbid")

    name: str = Field(min_length=1)
    level: SkillLevel = SkillLevel.unspecified
    years_experience: float | None = Field(default=None, ge=0)
    evidence: str | None = None


class ProfessionalProfile(BaseModel):
    model_config = ConfigDict(extra="forbid")

    full_name: str = Field(min_length=1)
    email: str = Field(min_length=3)
    phone: str | None = None
    location: str | None = None
    headline: str | None = None
    summary: str | None = None
    skills: list[Skill] = Field(default_factory=list)
    certifications: list[str] = Field(default_factory=list)
    experiences: list[Experience] = Field(default_factory=list)
    education: list[Education] = Field(default_factory=list)

    @field_validator("skills", mode="before")
    @classmethod
    def normalize_skills(cls, value: list[Skill | str]) -> list[Skill | str]:
        return [Skill(name=item) if isinstance(item, str) else item for item in value]


class ProfileDraft(BaseModel):
    """Datos detectados automáticamente, pendientes de revisión humana."""

    full_name: str | None = None
    email: str | None = None
    phone: str | None = None
    location: str | None = None
    headline: str | None = None
    summary: str | None = None
    skills: list[Skill] = Field(default_factory=list)
    certifications: list[str] = Field(default_factory=list)
    experiences: list[Experience] = Field(default_factory=list)
    education: list[Education] = Field(default_factory=list)
