import 'package:shared_preferences/shared_preferences.dart';

/// Local storage for "My Snippets": one JSON list under [snippetsKey].
class SnippetsLocal {
  static const String snippetsKey = 'pypath_snippets';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// The saved snippets JSON (null if none).
  Future<String?> read() async => (await _instance()).getString(snippetsKey);

  /// Re-reads the store from disk (pull-to-refresh).
  Future<void> reload() async => (await _instance()).reload();

  Future<void> write(String json) async =>
      (await _instance()).setString(snippetsKey, json);
}
