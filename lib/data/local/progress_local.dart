import 'package:shared_preferences/shared_preferences.dart';

/// Local storage for learning progress (SharedPreferences).
///
/// [open] (or [reload]) must complete before the synchronous getters are
/// read. Every key starts with `pypath_`, so the backup includes them.
class ProgressLocal {
  static const String completedTopicsKey = 'pypath_completed_topics';
  static const String unlockedPhasesKey = 'pypath_unlocked_phases';
  static const String quizScoresKey = 'pypath_quiz_scores';
  static const String bookmarksKey = 'pypath_bookmarks';
  static const String studyDaysKey = 'pypath_study_days';
  static const String studySecondsKey = 'pypath_study_seconds';
  static const String dailySecondsKey = 'pypath_daily_seconds';
  static const String bestStreakKey = 'pypath_best_streak';
  static const String quizHistoryKey = 'pypath_quiz_history';
  static const String lastTopicKey = 'pypath_last_topic';
  static const String difficultKey = 'pypath_difficult_topics';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async =>
      _prefs ??= await SharedPreferences.getInstance();

  SharedPreferences get _p => _prefs!;

  /// Opens the store (start-up).
  Future<void> open() async => _prefs = await SharedPreferences.getInstance();

  /// Re-reads everything from disk.
  Future<void> reload() async => (await _instance()).reload();

  // ---- reads (after open / reload) -----------------------------------------
  List<String> get completedTopics =>
      _p.getStringList(completedTopicsKey) ?? const [];
  String? get lastTopic => _p.getString(lastTopicKey);
  List<String> get difficultTopics =>
      _p.getStringList(difficultKey) ?? const [];
  List<String> get unlockedPhases =>
      _p.getStringList(unlockedPhasesKey) ?? const [];
  String? get quizScoresJson => _p.getString(quizScoresKey);
  List<String> get bookmarks => _p.getStringList(bookmarksKey) ?? const [];
  List<String> get studyDays => _p.getStringList(studyDaysKey) ?? const [];
  int get studySeconds => _p.getInt(studySecondsKey) ?? 0;
  String? get dailySecondsJson => _p.getString(dailySecondsKey);
  int get bestStreak => _p.getInt(bestStreakKey) ?? 0;
  String? get quizHistoryJson => _p.getString(quizHistoryKey);

  // ---- writes ---------------------------------------------------------------
  Future<void> saveCompletedTopics(List<String> ids) async =>
      (await _instance()).setStringList(completedTopicsKey, ids);
  Future<void> saveUnlockedPhases(List<String> ids) async =>
      (await _instance()).setStringList(unlockedPhasesKey, ids);
  Future<void> saveQuizScoresJson(String json) async =>
      (await _instance()).setString(quizScoresKey, json);
  Future<void> saveQuizHistoryJson(String json) async =>
      (await _instance()).setString(quizHistoryKey, json);
  Future<void> saveStudyDays(List<String> days) async =>
      (await _instance()).setStringList(studyDaysKey, days);
  Future<void> saveStudySeconds(int seconds) async =>
      (await _instance()).setInt(studySecondsKey, seconds);
  Future<void> saveDailySecondsJson(String json) async =>
      (await _instance()).setString(dailySecondsKey, json);
  Future<void> saveBestStreak(int streak) async =>
      (await _instance()).setInt(bestStreakKey, streak);
  Future<void> saveBookmarks(List<String> ids) async =>
      (await _instance()).setStringList(bookmarksKey, ids);
  Future<void> saveLastTopic(String id) async =>
      (await _instance()).setString(lastTopicKey, id);
  Future<void> saveDifficultTopics(List<String> ids) async =>
      (await _instance()).setStringList(difficultKey, ids);

  /// Removes the progress keys cleared by "Reset progress" (bookmarks, last
  /// topic and the review list are kept, as before).
  Future<void> clearProgress() async {
    final prefs = await _instance();
    await prefs.remove(completedTopicsKey);
    await prefs.remove(unlockedPhasesKey);
    await prefs.remove(quizScoresKey);
    await prefs.remove(studyDaysKey);
    await prefs.remove(studySecondsKey);
    await prefs.remove(dailySecondsKey);
    await prefs.remove(bestStreakKey);
    await prefs.remove(quizHistoryKey);
  }
}
