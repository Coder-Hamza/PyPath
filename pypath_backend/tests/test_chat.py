"""POST /chat end to end (Gemini mocked)."""

import httpx
import pytest

BODY = {
    "message": "What is a list?",
    "history": [
        {"role": "assistant", "content": "Hi!"},
        {"role": "user", "content": "Hello"},
        {"role": "assistant", "content": "How can I help?"},
    ],
    "phase": 2,
    "completed_topics": 5,
    "goal": "Get a Job",
}


def test_reply_and_request_shape(client, gemini):
    gemini.reply("A list holds items.")
    r = client.post("/chat", json=BODY)
    assert r.status_code == 200 and r.json() == {"reply": "A list holds items."}
    assert gemini.request.headers["x-goog-api-key"] == "test-key"
    assert gemini.request.url.path.endswith("/models/gemini-3.5-flash-lite:generateContent")
    sent = gemini.json
    assert [c["role"] for c in sent["contents"]] == ["user", "model", "user"]
    assert sent["contents"][-1]["parts"][0]["text"] == "What is a list?"
    prompt = sent["systemInstruction"]["parts"][0]["text"]
    assert "Phase 2" in prompt and "5 topics" in prompt and "Get a Job" in prompt
    assert sent["generationConfig"] == {"temperature": 0.4, "maxOutputTokens": 1024}


def test_history_limited_and_no_duplicate(client, gemini):
    gemini.reply("x")
    hist = [{"role": "user" if i % 2 == 0 else "assistant", "content": f"m{i}"} for i in range(30)]
    hist.append({"role": "user", "content": "What is a list?"})
    r = client.post("/chat", json={**BODY, "history": hist})
    assert r.status_code == 200
    texts = [p["text"] for c in gemini.json["contents"] for p in c["parts"]]
    assert texts.count("What is a list?") == 1
    assert len(texts) <= 10


@pytest.mark.parametrize("key", ["", "your_key_here"])
def test_missing_key(make_client, gemini, key):
    r = make_client(key).post("/chat", json=BODY)
    assert r.status_code == 503 and r.json()["detail"]["code"] == "server_config"
    assert gemini.request is None, "Gemini must not be called without a key"


@pytest.mark.parametrize(
    "g_status, g_body, status, code",
    [
        (429, {"error": {"message": "Quota exceeded per day"}}, 429, "quota_exceeded"),
        (429, {"error": {"message": "slow down"}}, 429, "rate_limited"),
        (400, {"error": {"message": "API key not valid", "details": [{"reason": "API_KEY_INVALID"}]}},
         503, "server_config"),
        (403, {}, 503, "server_config"),
        (404, {}, 503, "server_config"),
        (400, {"error": {"message": "bad"}}, 400, "bad_request"),
        (500, {}, 503, "server"),
        (418, {}, 502, "unknown"),
        (200, {"candidates": []}, 400, "blocked"),
        (200, {"candidates": [{"finishReason": "SAFETY"}]}, 400, "blocked"),
        (200, {"candidates": [{"content": {"parts": []}}]}, 502, "empty_reply"),
    ],
)
def test_errors_are_mapped(client, gemini, g_status, g_body, status, code):
    gemini.status, gemini.payload = g_status, g_body
    r = client.post("/chat", json=BODY)
    assert (r.status_code, r.json()["detail"]["code"]) == (status, code)
    assert r.json()["detail"]["message"]


def test_network_and_timeout(client, gemini):
    gemini.exc = httpx.ReadTimeout("t")
    r = client.post("/chat", json=BODY)
    assert r.status_code == 504 and r.json()["detail"]["code"] == "timeout"
    gemini.exc = httpx.ConnectError("c")
    r = client.post("/chat", json=BODY)
    assert r.status_code == 502 and r.json()["detail"]["code"] == "upstream_unreachable"


def test_validation_error(client):
    r = client.post("/chat", json={**BODY, "message": ""})
    assert r.status_code == 422 and r.json()["detail"]["code"] == "bad_request"


def test_cors(client):
    r = client.options(
        "/chat", headers={"Origin": "http://x.com", "Access-Control-Request-Method": "POST"}
    )
    assert r.headers.get("access-control-allow-origin") in ("*", "http://x.com")


def test_falls_back_to_next_model_when_busy(make_client, gemini):
    calls = []

    def handler(request):
        calls.append(request.url.path)
        if len(calls) == 1:
            return httpx.Response(503, json={"error": {"message": "high demand"}})
        if len(calls) == 2:
            raise httpx.ReadTimeout("slow")
        return httpx.Response(200, json={"candidates": [{"content": {"parts": [
            {"text": "thinking...", "thought": True}, {"text": "Hello!"}]}}]})

    gemini.handler = handler
    r = make_client().post("/chat", json=BODY)
    assert r.status_code == 200 and r.json() == {"reply": "Hello!"}
    assert [c.split("/models/")[1] for c in calls] == [
        "gemini-3.5-flash-lite:generateContent",
        "gemini-3.5-flash:generateContent",
        "gemini-3.1-flash-lite:generateContent",
    ]


def test_bad_request_is_not_retried(make_client, gemini):
    calls = []

    def handler(request):
        calls.append(1)
        return httpx.Response(400, json={"error": {"message": "bad"}})

    gemini.handler = handler
    r = make_client().post("/chat", json=BODY)
    assert r.status_code == 400 and len(calls) == 1
