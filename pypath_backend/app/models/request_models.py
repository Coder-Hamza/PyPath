"""Pydantic request models."""

from typing import Literal

from pydantic import BaseModel, Field

from app.core.config import settings


class HistoryItem(BaseModel):
    role: Literal["user", "assistant", "model"]
    content: str = Field(max_length=settings.max_message_chars * 2)


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=settings.max_message_chars)
    history: list[HistoryItem] = Field(default_factory=list)
    phase: int = Field(default=1, ge=1, le=20)
    phase_title: str | None = Field(default=None, max_length=120)
    completed_topics: int = Field(default=0, ge=0, le=1000)
    goal: str | None = Field(default=None, max_length=120)
