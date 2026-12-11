"""Shared fixtures: a test client whose Gemini calls go to a mock transport."""

import json

import httpx
import pytest
from fastapi.testclient import TestClient

from app.api.dependencies import get_gemini_service, get_settings
from app.core.config import Settings
from app.services.gemini_service import GeminiService
from main import app


class FakeGemini:
    """Records the request and answers with a canned response (or raises)."""

    def __init__(self):
        self.status = 200
        self.payload: dict = {}
        self.exc: Exception | None = None
        self.request: httpx.Request | None = None
        self.json: dict | None = None

    def reply(self, text: str):
        self.status, self.payload = 200, {"candidates": [{"content": {"parts": [{"text": text}]}}]}

    def handler(self, request: httpx.Request) -> httpx.Response:
        if self.exc:
            raise self.exc
        self.request = request
        self.json = json.loads(request.content)
        return httpx.Response(self.status, json=self.payload)


@pytest.fixture
def gemini():
    return FakeGemini()


@pytest.fixture
def make_client(gemini):
    def _make(key: str = "test-key") -> TestClient:
        cfg = Settings(gemini_api_key=key, _env_file=None)
        app.dependency_overrides[get_settings] = lambda: cfg
        app.dependency_overrides[get_gemini_service] = lambda: GeminiService(
            cfg, transport=httpx.MockTransport(gemini.handler)
        )
        return TestClient(app)

    yield _make
    app.dependency_overrides.clear()


@pytest.fixture
def client(make_client):
    return make_client()
