"""Builds the tutor's system prompt and the Gemini conversation."""

from app.models.request_models import ChatRequest


def system_prompt(req: ChatRequest) -> str:
    phase = f"Phase {req.phase}" + (f" ({req.phase_title})" if req.phase_title else "")
    goal = f" Their goal is: {req.goal}." if req.goal else ""
    return (
        "You are PyPath AI, a friendly Python tutor. The student is currently on "
        f"{phase}. They have completed {req.completed_topics} topics.{goal} "
        "Answer only Python, SQL, AI/ML, and career questions. Keep answers short "
        "and beginner-friendly. Use simple examples."
    )


def build_contents(req: ChatRequest, max_history: int) -> list[dict]:
    """Last `max_history` history messages + the new message, in Gemini's format.

    Gemini wants the conversation to start with a user turn, and turns from the
    same role in a row are merged.
    """
    items = [(h.role, h.content) for h in req.history[-max_history:]]
    # The app may already include the new message as the last history item.
    if not items or items[-1] != ("user", req.message):
        items.append(("user", req.message))

    contents: list[dict] = []
    for role, text in items:
        g_role = "user" if role == "user" else "model"
        if not contents and g_role != "user":
            continue
        if contents and contents[-1]["role"] == g_role:
            contents[-1]["parts"].append({"text": text})
        else:
            contents.append({"role": g_role, "parts": [{"text": text}]})
    return contents
