"""Hugging Face Spaces entry point: re-exports the FastAPI app.

Note: the `app/` package sits next to this file and takes precedence for
`import app`, so the Docker image starts the server with `uvicorn main:app`
(see Dockerfile). This file is kept for tools that look for app.py.
"""

from main import app  # noqa: F401  (just re-export)
