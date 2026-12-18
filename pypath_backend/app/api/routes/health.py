"""Health check: GET /health (and GET / for hosts that probe the root)."""

from fastapi import APIRouter, Depends

from app.api.dependencies import get_settings
from app.core.config import Settings
from app.models.response_models import HealthResponse

router = APIRouter(tags=["health"])


@router.get("/health", response_model=HealthResponse)
@router.get("/", response_model=HealthResponse, include_in_schema=False)
async def health(cfg: Settings = Depends(get_settings)) -> HealthResponse:
    return HealthResponse(
        status="ok",
        service="PyPath AI backend",
        model=cfg.model,
        fallback_models=cfg.models[1:],
        key_configured=bool(cfg.api_key),
    )
