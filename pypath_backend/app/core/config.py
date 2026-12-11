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
    model: str = Field(
        default="gemini-flash-latest",
        validation_alias=AliasChoices("GEMINI_MODEL", "MODEL"),
    )
    max_history: int = 10
    max_message_chars: int = 4000
    timeout_seconds: float = 45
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
        key = self.gemini_api_key.strip()
        return "" if key in ("", PLACEHOLDER_KEY) else key

    @property
    def gemini_url(self) -> str:
        return (
            "https://generativelanguage.googleapis.com/v1beta/models/"
            f"{self.model}:generateContent"
        )

    @property
    def local_url(self) -> str:
        """Where `python main.py` / `uvicorn main:app --reload` serves locally."""
        return f"http://localhost:{self.port}"


settings = Settings()
