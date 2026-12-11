"""POST /chat: the AI tutor endpoint."""

from fastapi import APIRouter, Depends

from app.api.dependencies import get_gemini_service, get_settings
from app.core.config import Settings
from app.models.request_models import ChatRequest
from app.models.response_models import ChatReply
from app.services import prompt_service
from app.services.gemini_service import GeminiService

router = APIRouter(tags=["chat"])


@router.post("/chat", response_model=ChatReply)
async def chat(
    req: ChatRequest,
    gemini: GeminiService = Depends(get_gemini_service),
    cfg: Settings = Depends(get_settings),
) -> ChatReply:
    # Errors are AppError subclasses, turned into JSON by app.core.errors.
    reply = await gemini.generate(
        contents=prompt_service.build_contents(req, cfg.max_history),
        system_prompt=prompt_service.system_prompt(req),
    )
    return ChatReply(reply=reply)
