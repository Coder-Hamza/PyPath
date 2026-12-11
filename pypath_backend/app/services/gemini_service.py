"""All Gemini API logic: the HTTP call, reply parsing and error mapping."""

import httpx

from app.core.config import Settings
from app.core.errors import (
    AppError,
    BadRequestError,
    BlockedError,
    EmptyReplyError,
    QuotaExceededError,
    RateLimitedError,
    ServerConfigError,
    UnexpectedReplyError,
    UpstreamServerError,
    UpstreamTimeoutError,
    UpstreamUnreachableError,
)


class GeminiService:
    def __init__(self, settings: Settings, transport: httpx.AsyncBaseTransport | None = None):
        self.settings = settings
        self._transport = transport  # tests pass a mock transport

    async def generate(self, contents: list[dict], system_prompt: str) -> str:
        """Sends the conversation to Gemini and returns the reply text.

        Raises an `AppError` subclass for every failure.
        """
        key = self.settings.api_key
        if not key:
            raise ServerConfigError(
                "PyPath AI is not set up yet (missing GEMINI_API_KEY on the server)."
            )

        payload = {
            "contents": contents,
            "systemInstruction": {"parts": [{"text": system_prompt}]},
            "generationConfig": {
                "temperature": self.settings.temperature,
                "maxOutputTokens": self.settings.max_output_tokens,
            },
        }

        try:
            async with httpx.AsyncClient(
                timeout=self.settings.timeout_seconds, transport=self._transport
            ) as client:
                response = await client.post(
                    self.settings.gemini_url,
                    headers={"x-goog-api-key": key, "Content-Type": "application/json"},
                    json=payload,
                )
        except httpx.TimeoutException as e:
            raise UpstreamTimeoutError() from e
        except httpx.HTTPError as e:
            raise UpstreamUnreachableError() from e

        if response.status_code != 200:
            raise self._error_for(response)

        try:
            data = response.json()
        except ValueError as e:
            raise UnexpectedReplyError() from e
        return self._parse_reply(data)

    @staticmethod
    def _parse_reply(data: dict) -> str:
        candidates = data.get("candidates") or []
        if not candidates:
            raise BlockedError()  # the prompt itself was blocked
        first = candidates[0] or {}
        parts = (first.get("content") or {}).get("parts") or []
        text = "".join(p.get("text", "") for p in parts if isinstance(p, dict)).strip()
        if text:
            return text
        if first.get("finishReason") == "SAFETY":
            raise BlockedError()
        raise EmptyReplyError()

    def _error_for(self, response: httpx.Response) -> AppError:
        """Turns a Gemini error response into a friendly AppError."""
        message, reasons = "", ""
        try:
            err = response.json().get("error") or {}
            message = str(err.get("message", ""))
            reasons = " ".join(str(d.get("reason", "")) for d in err.get("details") or [])
        except Exception:  # body was not JSON
            pass
        lower = message.lower()
        status = response.status_code

        if status in (401, 403) or "API_KEY_INVALID" in reasons or "api key not valid" in lower:
            # The server's key is wrong: not the learner's fault.
            return ServerConfigError()
        if status == 429:
            if "per day" in lower or "perday" in lower:
                return QuotaExceededError()
            return RateLimitedError()
        if status == 404:
            return ServerConfigError(f'The AI model "{self.settings.model}" is not available.')
        if status == 400:
            return BadRequestError()
        if status >= 500:
            return UpstreamServerError()
        return AppError(
            f"Something went wrong (error {status}). Please try again.",
            status_code=502,
            code="unknown",
        )
