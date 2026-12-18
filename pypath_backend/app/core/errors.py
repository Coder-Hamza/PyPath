"""Custom exceptions and the handlers that turn them into JSON.

Every error response looks like {"detail": {"code": "...", "message": "..."}};
the Flutter app maps `code` to its own error types and shows `message`.
"""

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse


class AppError(Exception):
    """Base error with an HTTP status, a machine code and a friendly message."""

    status_code = 500
    code = "unknown"
    message = "Something went wrong. Please try again."

    def __init__(self, message: str | None = None, *, status_code: int | None = None,
                 code: str | None = None):
        super().__init__(message or self.message)
        self.message = message or self.message
        if status_code is not None:
            self.status_code = status_code
        if code is not None:
            self.code = code

    def to_detail(self) -> dict:
        return {"code": self.code, "message": self.message}


class ServerConfigError(AppError):
    """The server itself is misconfigured (missing/invalid key, bad model)."""

    status_code = 503
    code = "server_config"
    message = "PyPath AI is not set up correctly. Please try again later."


class ModelUnavailableError(ServerConfigError):
    """The configured model does not exist (any more) for this key."""


class RateLimitedError(AppError):
    status_code = 429
    code = "rate_limited"
    message = "Too many requests right now. Wait a minute and try again."


class QuotaExceededError(AppError):
    status_code = 429
    code = "quota_exceeded"
    message = "PyPath AI has reached today's free limit. Try again tomorrow."


class BlockedError(AppError):
    status_code = 400
    code = "blocked"
    message = ("PyPath AI could not answer that message (blocked by safety filters). "
               "Try rephrasing your question.")


class BadRequestError(AppError):
    status_code = 400
    code = "bad_request"
    message = "PyPath AI could not process this message."


class UpstreamServerError(AppError):
    status_code = 503
    code = "server"
    message = "The AI service is having trouble right now. Please try again shortly."


class UpstreamTimeoutError(AppError):
    status_code = 504
    code = "timeout"
    message = "PyPath AI took too long to answer. Please try again."


class UpstreamUnreachableError(AppError):
    status_code = 502
    code = "upstream_unreachable"
    message = "Could not reach the AI service. Please try again shortly."


class EmptyReplyError(AppError):
    status_code = 502
    code = "empty_reply"
    message = "Got an empty reply from the AI. Please try again."


class UnexpectedReplyError(AppError):
    status_code = 502
    code = "unknown"
    message = "Got an unexpected reply from the AI. Please try again."


def register_exception_handlers(app: FastAPI) -> None:
    @app.exception_handler(AppError)
    async def app_error(_: Request, exc: AppError) -> JSONResponse:
        return JSONResponse(status_code=exc.status_code, content={"detail": exc.to_detail()})

    @app.exception_handler(RequestValidationError)
    async def validation_error(_: Request, exc: RequestValidationError) -> JSONResponse:
        return JSONResponse(
            status_code=422,
            content={
                "detail": {
                    "code": "bad_request",
                    "message": "The message could not be processed. Please try again.",
                    "errors": exc.errors(),
                }
            },
        )
