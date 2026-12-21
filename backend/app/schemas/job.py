from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class JobOffer(BaseModel):
    model_config = ConfigDict(extra="forbid")

    company: str = Field(min_length=1)
    title: str = Field(min_length=1)
    description: str = Field(min_length=20)
    source_url: str | None = None
    created_at: datetime | None = None
