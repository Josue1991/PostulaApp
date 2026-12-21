from typing import Literal

import httpx
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

from app.schemas.profile import ProfessionalProfile

router = APIRouter(prefix="/api/v1/ai", tags=["ai"])


class SummaryRequest(BaseModel):
    profile: ProfessionalProfile
    language: Literal["es", "en"] = "es"


class GeneratedText(BaseModel):
    text: str
    provider: str


class ResumeTranslationRequest(BaseModel):
    draft: dict[str, object]


def _ollama_json(prompt: str) -> dict[str, object]:
    try:
        response = httpx.post(
            "http://localhost:11434/api/generate",
            json={
                "model": "llama3.2",
                "prompt": prompt,
                "format": "json",
                "stream": False,
            },
            timeout=90,
        )
        response.raise_for_status()
        result = response.json().get("response", "")
        value = __import__("json").loads(result)
        if not isinstance(value, dict):
            raise ValueError("La respuesta de Ollama no es un objeto JSON")
        return value
    except (httpx.HTTPError, ValueError, TypeError) as error:
        raise HTTPException(
            status_code=503,
            detail="Ollama no está disponible para traducir el CV",
        ) from error


@router.post("/summary", response_model=GeneratedText)
def generate_summary(request: SummaryRequest) -> GeneratedText:
    language = "English" if request.language == "en" else "Spanish"
    skills = ", ".join(skill.name for skill in request.profile.skills)
    experiences = "; ".join(
        f"{experience.role} at {experience.company}: {experience.description}"
        for experience in request.profile.experiences
    )
    prompt = (
        f"Write a concise professional resume summary in {language}. "
        "Use only the provided facts, do not invent information, and return only the summary.\n"
        f"Name: {request.profile.full_name}\n"
        f"Headline: {request.profile.headline or ''}\n"
        f"Skills: {skills}\n"
        f"Experience: {experiences}\n"
        f"Existing summary: {request.profile.summary or ''}"
    )
    try:
        response = httpx.post(
            "http://localhost:11434/api/generate",
            json={
                "model": "llama3.2",
                "prompt": prompt,
                "stream": False,
            },
            timeout=45,
        )
        response.raise_for_status()
        text = response.json().get("response", "").strip()
    except (httpx.HTTPError, ValueError) as error:
        raise HTTPException(
            status_code=503,
            detail="Ollama no está disponible en http://localhost:11434",
        ) from error
    if not text:
        raise HTTPException(status_code=503, detail="Ollama devolvió un texto vacío")
    return GeneratedText(text=text, provider="ollama")


@router.post("/translate-resume", response_model=dict[str, object])
def translate_resume(request: ResumeTranslationRequest) -> dict[str, object]:
    prompt = (
        "Translate this resume draft to professional English. Return only JSON with the "
        "same structure. Translate prose and labels, preserve names, technologies, "
        "companies, dates and facts, and do not invent information.\n"
        f"Draft JSON:\n{__import__('json').dumps(request.draft, ensure_ascii=False)}"
    )
    translated = _ollama_json(prompt)
    translated["language"] = "en"
    return translated
