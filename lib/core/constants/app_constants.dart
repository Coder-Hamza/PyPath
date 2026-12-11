/// App-wide constants: name, version and backend URLs.
library;

/// App name and version shown in About and Settings
/// (keep the version in sync with pubspec.yaml `version`).
class AppInfo {
  AppInfo._();
  static const String name = 'PyPath';
  static const String version = '2.0.0';
  static const String build = '4';

  /// Name used before the learner enters their own.
  static const String defaultDisplayName = 'Learner';
}

// ---------------------------------------------------------------------------
// Backend address. The Gemini API key lives on the PyPath backend
// (pypath_backend/), so the app never needs one.
// ---------------------------------------------------------------------------

/// `true` while developing against `uvicorn main:app --reload` on this PC.
const bool useLocalBackend = false;

/// Your deployed backend (Hugging Face Space). Replace YOUR_HF_USERNAME after
/// deploying: `https://<username>-<space-name>.hf.space/chat`
const String productionBackendUrl =
    'https://YOUR_HF_USERNAME-pypath-backend.hf.space/chat';

/// The PC's localhost as seen from the Android emulator.
/// (For Chrome/desktop use 'http://localhost:8000/chat'; for a real phone use
/// your PC's Wi-Fi IP, e.g. 'http://192.168.1.20:8000/chat'.)
const String localBackendUrl = 'http://10.0.2.2:8000/chat';

/// The URL the app sends chat messages to.
const String backendUrl = useLocalBackend
    ? localBackendUrl
    : productionBackendUrl;
