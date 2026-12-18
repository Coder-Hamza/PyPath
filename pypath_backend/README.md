---
title: PyPath Backend
emoji: 🐍
colorFrom: blue
colorTo: purple
sdk: docker
app_port: 7860
pinned: false
---

# PyPath AI backend

A FastAPI server for the PyPath AI tutor. It holds the Gemini API key, so the
app doesn't need one.

## Setup

```bash
python -m venv .venv
.venv\Scripts\activate          # Windows  (macOS/Linux: source .venv/bin/activate)
pip install -r requirements.txt  # add -dev for pytest: pip install -r requirements-dev.txt
# put your key in .env:  GEMINI_API_KEY=...
uvicorn main:app --reload       # http://localhost:8000  (docs at /docs)
python -m pytest                # tests (Gemini is mocked)
```

## Deploy on Hugging Face Spaces (free)

1. Create a Space at huggingface.co/new-space. Choose **Docker** as the SDK
   and **Blank** as the template.
2. Push the contents of this folder to the Space repo. Don't include `.env`;
   it's in `.gitignore` and `.dockerignore`.
3. In the Space's **Settings → Variables and secrets**, add a **secret**
   `GEMINI_API_KEY`.
4. Once it builds, open `https://<username>-<space-name>.hf.space/health`.
5. Put `https://<username>-<space-name>.hf.space/chat` in the app's
   `lib/core/constants/app_constants.dart` → `productionBackendUrl`.

The `Dockerfile` serves on port 7860, the port Spaces expects (`app_port`
above).

## Deploy on Vercel

`vercel.json` builds `main.py` with `@vercel/python` and sends every path to it.

1. Import the repo at vercel.com/new and set **Root Directory** to
   `pypath_backend`. Or run `vercel` inside this folder.
2. Add the environment variable `GEMINI_API_KEY` under Settings →
   Environment Variables, then redeploy.
3. Open `https://<project>.vercel.app/health`, then use
   `https://<project>.vercel.app/chat` as the app's `productionBackendUrl`.

`.vercelignore` keeps `.env` and `.venv/` from being uploaded.

## Endpoints

| Method | Path | Returns |
|---|---|---|
| POST | `/chat` | `{"reply": "..."}` for `{"message", "history", "phase", "phase_title", "completed_topics", "goal"}` |
| GET | `/health` (and `/`) | `{"status": "ok", "model": ..., "key_configured": true}` |

Errors look like `{"detail": {"code": "...", "message": "..."}}`. The codes are
`server_config`, `rate_limited`, `quota_exceeded`, `blocked`, `bad_request`,
`server`, `timeout`, `upstream_unreachable`, `empty_reply` and `unknown`.

## Settings (environment variables or `.env`)

| Variable | Default |
|---|---|
| `GEMINI_API_KEY` | (required for `/chat`) |
| `GEMINI_MODEL` (or `MODEL`) | `gemini-flash-latest` |
| `MAX_HISTORY` | `10` |
| `TIMEOUT_SECONDS` | `45` |

## Layout

```
main.py                  app setup: CORS, error handlers, routers
app/core/config.py       Settings (pydantic-settings)
app/core/errors.py       AppError subclasses + JSON error handlers
app/api/dependencies.py  get_settings, get_gemini_service
app/api/routes/chat.py   POST /chat
app/api/routes/health.py GET /health
app/services/gemini_service.py  Gemini HTTP call, reply parsing, error mapping
app/services/prompt_service.py  system prompt + conversation building
app/models/              request / response models
tests/                   pytest (conftest overrides the Gemini transport)
```
