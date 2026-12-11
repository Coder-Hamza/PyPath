import 'package:shared_preferences/shared_preferences.dart';

/// Local storage for topic notes: one JSON string under [notesKey].
class NotesLocal {
  static const String notesKey = 'pypath_notes';

  SharedPreferences? _prefs;

  /// The saved notes JSON (null if none). Re-opens the store each time.
  Future<String?> read() async {
    final prefs = _prefs = await SharedPreferences.getInstance();
    return prefs.getString(notesKey);
  }

  Future<void> write(String json) async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(notesKey, json);
  }
}
