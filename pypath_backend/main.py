"""PyPath AI backend entry point.

Run locally:  uvicorn main:app --reload      (http://localhost:8000, docs at /docs)
"""

import logging

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.routes import chat, health
from app.core.config import settings
from app.core.errors import register_exception_handlers

# Upstream failures are logged (model, status, Gemini's message) so they show
# up in `vercel logs` / the Spaces log instead of only as a generic reply.
logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")

app = FastAPI(title="PyPath Backend", version="1.1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # open for now; restrict to your web domain later
    allow_methods=["*"],
    allow_headers=["*"],
)
register_exception_handlers(app)

app.include_router(chat.router)
app.include_router(health.router)


if __name__ == "__main__":
    import uvicorn

    print(f"PyPath backend running at {settings.local_url}  (docs: {settings.local_url}/docs)")
    uvicorn.run("main:app", host="0.0.0.0", port=settings.port, reload=True)
