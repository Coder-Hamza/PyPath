"""All Gemini API logic: the HTTP call, reply parsing and error mapping."""

import logging
import time

import httpx

from app.core.config import Settings
from app.core.errors import (
    AppError,
    BadRequestError,
    BlockedError,
    EmptyReplyError,
    ModelUnavailableError,
    QuotaExceededError,
    RateLimitedError,
    ServerConfigError,
    UnexpectedReplyError,
    UpstreamServerError,
    UpstreamTimeoutError,
    UpstreamUnreachableError,
)

log = logging.getLogger("pypath.gemini")

# Failures where another model may still answer (busy, slow, gone, quota).
RETRYABLE = (
    UpstreamTimeoutError,
    UpstreamUnreachableError,
    UpstreamServerError,
    RateLimitedError,
    QuotaExceededError,
    ModelUnavailableError,
)


class GeminiService:
    def __init__(self, settings: Settings, transport: httpx.AsyncBaseTransport | None = None):
        self.settings = settings
        self._transport = transport  # tests pass a mock transport

    async def generate(self, contents: list[dict], system_prompt: str) -> str:
        """Sends the conversation to Gemini and returns the reply text.

        Tries the main model, then each fallback model while time is left.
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

        deadline = time.monotonic() + self.settings.total_timeout_seconds
        last_error: AppError = UpstreamTimeoutError()
        async with httpx.AsyncClient(transport=self._transport) as client:
            for model in self.settings.models:
                remaining = deadline - time.monotonic()
                if remaining < 2:
                    break
                try:
                    return await self._call(
                        client, model, key, payload,
                        min(self.settings.timeout_seconds, remaining),
                    )
                except RETRYABLE as e:
                    log.warning("Gemini model %s failed (%s); trying next", model, e.code)
                    last_error = e
        raise last_error

    async def _call(
        self, client: httpx.AsyncClient, model: str, key: str, payload: dict, timeout: float
    ) -> str:
        """One request to one model."""
        try:
            response = await client.post(
                self.settings.gemini_url_for(model),
                headers={"x-goog-api-key": key, "Content-Type": "application/json"},
                json=payload,
                timeout=timeout,
            )
        except httpx.TimeoutException as e:
            log.warning("Gemini %s timed out after %.0fs", model, timeout)
            raise UpstreamTimeoutError() from e
        except httpx.HTTPError as e:
            log.warning("Gemini %s unreachable: %r", model, e)
            raise UpstreamUnreachableError() from e

        if response.status_code != 200:
            log.warning(
                "Gemini %s returned HTTP %s: %s",
                model, response.status_code, response.text[:300],
            )
            raise self._error_for(response, model)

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
        # Thinking models may add "thought" parts; only the answer is shown.
        text = "".join(
            p.get("text", "") for p in parts if isinstance(p, dict) and not p.get("thought")
        ).strip()
        if text:
            return text
        if first.get("finishReason") == "SAFETY":
            raise BlockedError()
        raise EmptyReplyError()

    def _error_for(self, response: httpx.Response, model: str) -> AppError:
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
            return ModelUnavailableError(f'The AI model "{model}" is not available.')
        if status == 400:
            return BadRequestError()
        if status >= 500:
            return UpstreamServerError()
        return AppError(
            f"Something went wrong (error {status}). Please try again.",
            status_code=502,
            code="unknown",
        )
