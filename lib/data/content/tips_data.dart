import '../../core/utils/day.dart';

/// "Tip of the day": a few tips per phase; the one shown rotates daily.
class TipsData {
  TipsData._();

  static const Map<int, List<String>> byPhase = {
    1: [
      'Type every example yourself instead of copy-pasting — your fingers learn too.',
      'Use print() generously. Seeing values is the fastest way to understand code.',
      'Read error messages from the bottom up: the last line says what went wrong.',
      'Name variables like you would explain them to a friend: total_price, not tp.',
      'Python cares about indentation. Use 4 spaces and let your editor do it.',
    ],
    2: [
      'Prefer f-strings: f"Hi {name}" is cleaner than "Hi " + name.',
      'When a function grows past ~20 lines, split it into smaller functions.',
      'Use a list comprehension when it fits on one readable line — otherwise a loop.',
      'Catch specific exceptions (ValueError) instead of a bare except.',
      'Virtual environments keep each project\'s packages separate: python -m venv .venv',
    ],
    3: [
      'Always use parameter placeholders (?) in SQL — never build queries with f-strings.',
      'Start every query with SELECT … LIMIT 5 to peek at the data first.',
      'JOINs click once you draw the two tables and connect the matching columns.',
      'Add an index to columns you filter on often — it can make queries 100× faster.',
    ],
    4: [
      'Look at df.head(), df.info() and df.describe() before any analysis.',
      'Vectorised pandas/NumPy operations beat Python loops by a mile.',
      'Missing values hide everywhere: check df.isna().sum() early.',
      'A quick chart often reveals what a table of numbers hides.',
    ],
    5: [
      'Never hard-code API keys. Load them from environment variables.',
      'Be specific in prompts: role, task, format and an example beat a vague request.',
      'Set temperature low (0–0.3) when you need consistent, factual answers.',
      'Count tokens: shorter prompts are cheaper and faster.',
    ],
    6: [
      'Build chains step by step and print the output of each step while debugging.',
      'Prompt templates keep prompts reusable — avoid string-gluing in many places.',
      'Give the model memory only of what it needs; long histories cost tokens.',
      'Read the framework docs for your exact version — APIs change quickly.',
    ],
    7: [
      'RAG quality is mostly retrieval quality: tune chunk size and overlap first.',
      'Store the source with each chunk so answers can cite where they came from.',
      'Test retrieval separately: does the right chunk show up in the top 3?',
      'Embeddings of the question and the documents must use the same model.',
    ],
    8: [
      'Give agents few, well-described tools — clear tool docs beat clever prompts.',
      'Add a step limit to every agent loop so it can never run forever.',
      'Log every tool call and result: agent bugs are easier to see in a trace.',
      'Start with a simple workflow; reach for multi-agent setups only when needed.',
    ],
    9: [
      'Put configuration in environment variables, not in code.',
      'A small Dockerfile with a slim base image builds and deploys faster.',
      'Add a /health endpoint — every deployment platform loves one.',
      'Watch your cloud bill: set a budget alert on day one.',
    ],
    10: [
      'Your GitHub README is your shop window: screenshots, setup steps and a demo link.',
      'Build 2–3 projects that solve real problems rather than 10 tutorials.',
      'Practise explaining your projects out loud — interviews reward clear stories.',
      'Write about what you learn: one post a week builds a visible portfolio.',
    ],
  };

  /// Today's tip for [phaseId] (changes every day).
  static String tipFor(int phaseId, DateTime day) {
    final tips = byPhase[phaseId] ?? byPhase[1]!;
    final dayNumber = Day.between(DateTime(2024, 1, 1), day);
    return tips[dayNumber % tips.length];
  }
}
