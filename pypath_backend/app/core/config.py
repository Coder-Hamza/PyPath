"""Settings, read from environment variables (and `.env` when running locally)."""

from pathlib import Path

from pydantic import AliasChoices, Field
from pydantic_settings import BaseSettings, SettingsConfigDict

BACKEND_DIR = Path(__file__).resolve().parents[2]

# Placeholder written in the sample .env; treated as "no key".
PLACEHOLDER_KEY = "your_key_here"


class Settings(BaseSettings):
    # Empty default so the server still starts without a key and answers
    # /chat with a clear 503 "not set up" error instead of crashing.
    gemini_api_key: str = ""
    # gemini-flash-latest is often overloaded (503 or no answer at all), so the
    # default is the fast lite model, with fallbacks tried in order when a
    # model is busy, times out or is no longer available.
    model: str = Field(
        default="gemini-3.5-flash-lite",
        validation_alias=AliasChoices("GEMINI_MODEL", "MODEL"),
    )
    fallback_models: str = Field(
        default="gemini-3.5-flash,gemini-3.1-flash-lite,gemini-flash-latest",
        validation_alias=AliasChoices("GEMINI_FALLBACK_MODELS", "FALLBACK_MODELS"),
    )
    max_history: int = 10
    max_message_chars: int = 4000
    # Per model attempt; the whole request stays under total_timeout_seconds
    # so the app (60 s timeout) always gets an answer or a clear error.
    timeout_seconds: float = 20
    total_timeout_seconds: float = 50
    temperature: float = 0.4
    max_output_tokens: int = 1024
    port: int = 8000

    model_config = SettingsConfigDict(
        env_file=BACKEND_DIR / ".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def api_key(self) -> str:
        """The usable key, or "" when missing / still the placeholder."""
        # Also drop a byte-order mark: some shells add one when piping the key.
        key = self.gemini_api_key.replace("﻿", "").strip()
        return "" if key in ("", PLACEHOLDER_KEY) else key

    @property
    def models(self) -> list[str]:
        """The main model, then the fallbacks (no duplicates, no blanks)."""
        out: list[str] = []
        for m in [self.model, *self.fallback_models.split(",")]:
            m = m.strip()
            if m and m not in out:
                out.append(m)
        return out

    def gemini_url_for(self, model: str) -> str:
        return (
            "https://generativelanguage.googleapis.com/v1beta/models/"
            f"{model}:generateContent"
        )

    @property
    def gemini_url(self) -> str:
        return self.gemini_url_for(self.model)

    @property
    def local_url(self) -> str:
        """Where `python main.py` / `uvicorn main:app --reload` serves locally."""
        return f"http://localhost:{self.port}"


settings = Settings()
