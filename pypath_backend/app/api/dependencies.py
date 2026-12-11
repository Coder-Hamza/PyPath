"""FastAPI dependencies (overridable in tests)."""

from fastapi import Depends

from app.core.config import Settings, settings
from app.services.gemini_service import GeminiService


def get_settings() -> Settings:
    return settings


def get_gemini_service(cfg: Settings = Depends(get_settings)) -> GeminiService:
    return GeminiService(cfg)
