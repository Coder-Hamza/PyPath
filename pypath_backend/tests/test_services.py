"""Unit tests for the service layer (no HTTP)."""

from app.models.request_models import ChatRequest
from app.services import prompt_service


def test_system_prompt_with_and_without_extras():
    full = prompt_service.system_prompt(
        ChatRequest(message="hi", phase=3, phase_title="SQL", completed_topics=21, goal="Get a Job")
    )
    assert "Phase 3 (SQL)" in full and "completed 21 topics" in full and "Get a Job" in full
    bare = prompt_service.system_prompt(ChatRequest(message="hi"))
    assert "Phase 1." in bare and "goal" not in bare


def test_contents_start_with_user_and_merge_roles():
    req = ChatRequest(
        message="second try",
        history=[
            {"role": "assistant", "content": "old reply"},
            {"role": "user", "content": "first try"},
        ],
    )
    contents = prompt_service.build_contents(req, max_history=10)
    assert contents == [{"role": "user", "parts": [{"text": "first try"}, {"text": "second try"}]}]


def test_api_key_strips_bom_and_whitespace():
    from app.core.config import Settings

    s = Settings(gemini_api_key="﻿abc123 \n")
    assert s.api_key == "abc123"
