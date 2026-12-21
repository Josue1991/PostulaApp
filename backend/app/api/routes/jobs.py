from datetime import datetime, timezone
from html.parser import HTMLParser

import httpx
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from app.schemas.job import JobOffer
from app.db import list_jobs as db_list_jobs, save_job as db_save_job


router = APIRouter(prefix="/api/v1/jobs", tags=["jobs"])


class JobLinkRequest(BaseModel):
    url: str = Field(min_length=8)


class JobTextRequest(BaseModel):
    text: str = Field(min_length=20)


class _JobPageParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.title = ""
        self.meta: dict[str, str] = {}
        self.body: list[str] = []
        self._in_title = False

    def handle_starttag(
        self,
        tag: str,
        attrs: list[tuple[str, str | None]],
    ) -> None:
        values = dict(attrs)
        if tag == "title":
            self._in_title = True
        if tag == "meta":
            key = values.get("property") or values.get("name")
            content = values.get("content")
            if key and content:
                self.meta[key.lower()] = content.strip()

    def handle_endtag(self, tag: str) -> None:
        if tag == "title":
            self._in_title = False

    def handle_data(self, data: str) -> None:
        value = " ".join(data.split())
        if not value:
            return
        if self._in_title:
            self.title = f"{self.title} {value}".strip()
        self.body.append(value)
@router.get("", response_model=list[JobOffer])
def list_jobs() -> list[JobOffer]:
    return db_list_jobs()


@router.post("", response_model=JobOffer, status_code=201)
def create_job(job: JobOffer) -> JobOffer:
    saved_job = job.model_copy(
        update={"created_at": job.created_at or datetime.now(timezone.utc)}
    )
    return db_save_job(saved_job)


@router.post("/extract-link", response_model=JobOffer)
def extract_job_from_link(request: JobLinkRequest) -> JobOffer:
    if not request.url.startswith(("http://", "https://")):
        raise HTTPException(
            status_code=400,
            detail="El enlace debe usar HTTP o HTTPS",
        )
    try:
        response = httpx.get(
            request.url,
            follow_redirects=True,
            timeout=10,
            headers={"User-Agent": "AI-CV-Tailor/1.0"},
        )
        response.raise_for_status()
    except httpx.HTTPError as error:
        raise HTTPException(
            status_code=422,
            detail="No se pudo leer el enlace",
        ) from error

    parser = _JobPageParser()
    parser.feed(response.text)
    title = parser.meta.get("og:title") or parser.title or "Vacante extraída"
    description = (
        parser.meta.get("og:description")
        or parser.meta.get("description")
        or " ".join(parser.body[:80])
    )
    if len(description) < 20:
        raise HTTPException(
            status_code=422,
            detail="La página no contiene una descripción suficiente",
        )
    company = parser.meta.get("og:site_name") or parser.meta.get(
        "application-name",
    )
    return JobOffer(
        company=company or "Empresa por confirmar",
        title=title[:200],
        description=description[:10000],
        source_url=request.url,
    )


@router.post("/extract-text", response_model=JobOffer)
def extract_job_from_text(request: JobTextRequest) -> JobOffer:
    lines = [line.strip() for line in request.text.splitlines() if line.strip()]
    title = lines[0][:200] if lines else "Vacante extraída de imagen"
    description = request.text.strip()[:10000]
    return JobOffer(
        company="Empresa por confirmar",
        title=title,
        description=description,
    )
