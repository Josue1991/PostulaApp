from pydantic import BaseModel


class ExtractedDocument(BaseModel):
    filename: str
    content_type: str | None
    characters: int
    text: str


class ProfileParseRequest(BaseModel):
    text: str
