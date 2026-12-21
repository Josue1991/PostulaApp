from fastapi import APIRouter

from app.schemas.profile import ProfessionalProfile
from app.db import get_profile as db_get_profile, save_profile as db_save_profile


router = APIRouter(prefix="/api/v1/profile", tags=["profile"])

@router.get("", response_model=ProfessionalProfile | None)
def get_profile() -> ProfessionalProfile | None:
    """Obtiene el perfil profesional guardado en memoria."""
    return db_get_profile()


@router.put("", response_model=ProfessionalProfile)
def save_profile(profile: ProfessionalProfile) -> ProfessionalProfile:
    """Guarda o reemplaza el perfil profesional en memoria."""
    return db_save_profile(profile)
