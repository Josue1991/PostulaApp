from datetime import datetime
from typing import Any
from typing import Literal

from pydantic import BaseModel, Field


ApplicationStatus = Literal[
    "Pendiente",
    "Aplicada",
    "En revisión",
    "Entrevista",
    "Rechazada",
    "Oferta recibida",
    "Cerrada",
]


class JobApplication(BaseModel):
    id: int | None = None
    company: str = Field(min_length=1)
    title: str = Field(min_length=1)
    description: str = Field(min_length=20)
    source_url: str | None = None
    applied_at: datetime | None = None
    status: ApplicationStatus = "Pendiente"
    language: Literal["es", "en"] = "es"
    cv_document: str | None = None
    resume_document: str | None = None
    cover_letter_document: str | None = None
    notes: str | None = None
    generated_cv: dict[str, Any] | None = None
    generated_at: datetime | None = None
    generated_versions: list[dict[str, Any]] = Field(default_factory=list)
