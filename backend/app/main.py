from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.routes.profile import router as profile_router
from app.api.routes.jobs import router as jobs_router
from app.api.routes.analysis import router as analysis_router
from app.api.routes.matching import router as matching_router
from app.api.routes.documents import router as documents_router
from app.api.routes.tailoring import router as tailoring_router
from app.api.routes.applications import router as applications_router
from app.api.routes.drive import router as drive_router
from app.api.routes.ai import router as ai_router


app = FastAPI(
    title="AI CV Tailor API",
    version="0.1.0",
    description="API para adaptar un CV a ofertas laborales.",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[],
    allow_origin_regex=r"https?://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "OPTIONS"],
    allow_headers=["*"],
)

app.include_router(profile_router)
app.include_router(jobs_router)
app.include_router(analysis_router)
app.include_router(matching_router)
app.include_router(documents_router)
app.include_router(tailoring_router)
app.include_router(applications_router)
app.include_router(drive_router)
app.include_router(ai_router)


@app.get("/health", tags=["system"])
@app.get("/api/v1/health", tags=["system"])
def health_check() -> dict[str, str]:
    """Confirma que la API está disponible."""
    return {"status": "ok", "service": "ai-cv-tailor-api"}
