"""Pydantic response models."""

from pydantic import BaseModel


class ChatReply(BaseModel):
    reply: str


class HealthResponse(BaseModel):
    status: str
    service: str
    model: str
    key_configured: bool
