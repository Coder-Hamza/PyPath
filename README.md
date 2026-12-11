# PyPath — Zero to AI Engineer 🐍🤖

PyPath is a Flutter app that takes you from your first Python variable to
building AI applications. You follow one path: 74 bite-sized lessons in
10 phases, each with analogies, runnable code, common mistakes, a summary
and a quiz.

> Version 2.0.0 · Flutter 3.47 / Dart 3.13 · Android, iOS, Web and desktop

## The learning path

| Phase | Topic | Level |
|------:|-------|-------|
| 1–2 | Python foundations & intermediate Python | 🟢 Beginner |
| 3–5 | SQL & databases, data science, OpenAI / LLM APIs | 🟡 Intermediate |
| 6–10 | LangChain, RAG, AI agents, cloud deployment, job-ready | 🔴 Advanced |

Phases unlock one after another: pass every topic's quiz (50%+) to open the
next phase and earn a **certificate**.

## Features

- **Lessons:** concept, analogy, why it matters, code examples, common mistakes and summary.
  - Each lesson shows a reading progress bar and its read time.
  - Previous / next buttons, swipe navigation and related topics.
- **Quizzes:**
  - 30-second timer (optional) and Challenge Mode.
  - Haptic feedback and a review of wrong answers.
  - Score history, time taken, comparison with your last attempt, and sharing.
- **Gamification:**
  - XP and 7 levels (🐣 Hatchling → 🚀 AI Engineer).
  - A daily challenge in four kinds (quiz, code reading, concept recall, bug fix).
  - Streaks with freezes.
  - Phase certificates shared as images.
  - A progress card.
- **Remembering:**
  - Spaced-repetition revision (1, 3, 7 and 14 days later).
  - A "difficult" review list.
  - Notes per topic.
  - Bookmarks.
  - Glossary of 54 terms.
  - My Snippets code library.
- **Smart home screen:**
  - Greeting and daily goal.
  - "Continue learning", "Start here" for beginners, and a challenge banner.
  - Tip of the day.
  - Visual roadmap.
- **AI tutor:** chat with Google Gemini about any topic, through the PyPath backend (no API key needed in the app).
- **Offline-first:**
  - Lessons, quizzes, notes and the glossary work without internet.
  - Progress is backed up automatically to a local JSON file.
  - Progress can be exported as text.
- **Personal:**
  - Your name and Python level.
  - Daily goal and reminders.
  - Text size.
  - 3 dark themes (Dark, AMOLED Black, Dark Blue).

## Getting started

```bash
flutter pub get
flutter run            # on a connected device or emulator
flutter run -d chrome  # in the browser
```

The AI tutor talks to the small FastAPI server in `pypath_backend/`, which
holds the Gemini API key. See `pypath_backend/README.md` to run it, and set
`productionBackendUrl` / `useLocalBackend` in `lib/services/gemini_client.dart`.

## Development

```bash
flutter analyze   # static analysis (kept at zero issues)
flutter test      # unit + widget tests
flutter build web # production web build in build/web
```

### Project layout

```
lib/
  core/
    constants/    app_constants.dart (name, version, backend URLs), app_colors.dart
    errors/       failures.dart (error types), exceptions.dart
    theme/        app_theme.dart
    utils/        day.dart, extensions.dart
  data/
    content/      lessons (phase_01…phase_10), phases, glossary, challenge bank, tips
    local/        progress_local, notes_local, snippets_local (SharedPreferences)
  domain/models/  phase, topic, quiz, difficulty, XP level, daily challenge,
                  snippet, certificate, chat message, glossary term
  presentation/
    screens/      home, roadmap, topic, quiz, glossary, snippets, settings…
    widgets/      cards, animations (motion.dart), onboarding art, code blocks…
  services/       progress, settings, XP, daily challenge, revision, snippets,
                  certificates, reports, backup, connectivity, chat…
test/             unit and widget tests
pypath_backend/   FastAPI server for the AI tutor (see its README)
```

State is managed with `provider` ChangeNotifiers. All data is stored with
`shared_preferences` under keys starting with `pypath_`, so the backup
service can save and restore everything.

## Privacy

Your progress, notes and snippets stay on your device. Only questions you
send to the AI tutor go to the PyPath backend and on to Google Gemini.

---

Made with ❤️ in Pakistan 🇵🇰
