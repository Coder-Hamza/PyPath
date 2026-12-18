import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../domain/models/difficulty.dart';

/// Why the learner is using PyPath (asked during onboarding).
enum LearningGoal {
  getAJob('Get a Job', '💼'),
  freelancing('Freelancing', '🌍'),
  personalProjects('Personal Projects', '🛠️'),
  learnAi('Learn AI', '🤖');

  final String label;
  final String emoji;
  const LearningGoal(this.label, this.emoji);

  IconData get icon => switch (this) {
    LearningGoal.getAJob => Icons.work_rounded,
    LearningGoal.freelancing => Icons.public_rounded,
    LearningGoal.personalProjects => Icons.construction_rounded,
    LearningGoal.learnAi => Icons.smart_toy_rounded,
  };

  Color get color => switch (this) {
    LearningGoal.getAJob => const Color(0xFF00D4FF),
    LearningGoal.freelancing => const Color(0xFF00E676),
    LearningGoal.personalProjects => const Color(0xFFFFC857),
    LearningGoal.learnAi => const Color(0xFFB388FF),
  };

  static LearningGoal? fromName(String? name) {
    for (final g in values) {
      if (g.name == name) return g;
    }
    return null;
  }
}

/// "Current Python level?" from onboarding.
enum PythonLevel {
  beginner(
    'Complete Beginner',
    '🐣',
    'Never written code? Perfect — start with Phase 1 and take it one topic at a time.',
  ),
  little(
    'Know a Little',
    '🌱',
    'Nice! Breeze through Phase 1 to fill the gaps — the quizzes show what to revisit.',
  ),
  intermediate(
    'Intermediate',
    '🚀',
    'Great base! Pass the Phase 1–2 quizzes quickly to unlock SQL, data science and AI.',
  ),
  advanced(
    'Advanced',
    '🧠',
    'Welcome, pro! Speed-run the early quizzes and head for LangChain, RAG and agents.',
  );

  final String label;
  final String emoji;

  /// Welcome message shown for this level.
  final String welcome;
  const PythonLevel(this.label, this.emoji, this.welcome);

  IconData get icon => switch (this) {
    PythonLevel.beginner => Icons.egg_rounded,
    PythonLevel.little => Icons.spa_rounded,
    PythonLevel.intermediate => Icons.rocket_launch_rounded,
    PythonLevel.advanced => Icons.psychology_rounded,
  };

  Color get color => switch (this) {
    PythonLevel.beginner => const Color(0xFF7FDBFF),
    PythonLevel.little => const Color(0xFF00E676),
    PythonLevel.intermediate => const Color(0xFF00D4FF),
    PythonLevel.advanced => const Color(0xFFB388FF),
  };

  static PythonLevel? fromName(String? name) {
    for (final l in values) {
      if (l.name == name) return l;
    }
    return null;
  }
}

/// Lesson text size (Settings → Text size).
enum LessonTextSize {
  small('Small', 0.9),
  medium('Medium', 1.0),
  large('Large', 1.2);

  final String label;

  /// Multiplier applied to lesson content text.
  final double scale;
  const LessonTextSize(this.label, this.scale);

  static LessonTextSize fromName(String? name) => values.firstWhere(
    (v) => v.name == name,
    orElse: () => LessonTextSize.medium,
  );
}

/// Onboarding answers, study goals and app settings, in SharedPreferences.
class UserPrefsService extends ChangeNotifier {
  static const String _onboardingDoneKey = 'pypath_onboarding_done';
  static const String _dailyGoalKey = 'pypath_daily_goal_minutes';
  static const String _learningGoalKey = 'pypath_learning_goal';
  static const String _usernameKey = 'pypath_username';
  static const String _timerKey = 'pypath_quiz_timer';
  static const String _challengeKey = 'pypath_challenge_mode';
  static const String _textSizeKey = 'pypath_text_size';
  static const String _themeKey = 'pypath_theme';
  static const String _difficultyFilterKey = 'pypath_difficulty_filter';
  static const String _pythonLevelKey = 'pypath_python_level';
  static const String _hapticsKey = 'pypath_haptics';

  /// Choices offered for "How many minutes per day can you study?".
  /// 60 is shown as "60 min+".
  static const List<int> dailyGoalOptions = [15, 30, 45, 60];
  static const int defaultDailyGoal = 30;
  static const int maxUsernameLength = 24;

  SharedPreferences? _prefs;

  bool _onboardingDone = false;
  int _dailyGoalMinutes = defaultDailyGoal;
  LearningGoal? _learningGoal;
  String _username = '';
  bool _timerEnabled = true;
  bool _challengeMode = false;
  LessonTextSize _textSize = LessonTextSize.medium;
  AppThemeVariant _theme = AppThemeVariant.dark;
  Difficulty? _difficultyFilter;
  PythonLevel? _pythonLevel;
  bool _haptics = true;

  /// Self-reported Python level (null if never answered).
  PythonLevel? get pythonLevel => _pythonLevel;

  /// Vibration feedback for right / wrong quiz answers.
  bool get hapticsEnabled => _haptics;

  bool get onboardingDone => _onboardingDone;
  int get dailyGoalMinutes => _dailyGoalMinutes;
  LearningGoal? get learningGoal => _learningGoal;

  /// The learner's name ('' if not set).
  String get username => _username;

  static const String defaultDisplayName = AppInfo.defaultDisplayName;

  /// Name for greetings: the username, or "Learner".
  String get displayName => _username.isEmpty ? defaultDisplayName : _username;

  /// 30-second timer per quiz question.
  bool get timerEnabled => _timerEnabled;

  /// Challenge mode: shuffled questions, no hints, timer always on.
  bool get challengeMode => _challengeMode;

  /// Effective timer setting (challenge mode forces it on).
  bool get quizTimerOn => _timerEnabled || _challengeMode;

  LessonTextSize get textSize => _textSize;
  AppThemeVariant get themeVariant => _theme;

  /// Home screen difficulty filter (null = All).
  Difficulty? get difficultyFilter => _difficultyFilter;

  static String dailyGoalLabel(int minutes) =>
      minutes >= 60 ? '60 min+' : '$minutes min';

  Future<void> init() async {
    final prefs = _prefs = await SharedPreferences.getInstance();
    _load(prefs);
  }

  /// Re-reads everything (after restoring a backup).
  Future<void> reload() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.reload();
    _load(prefs);
  }

  void _load(SharedPreferences prefs) {
    _onboardingDone = prefs.getBool(_onboardingDoneKey) ?? false;
    final goal = prefs.getInt(_dailyGoalKey);
    _dailyGoalMinutes = goal != null && goal > 0 ? goal : defaultDailyGoal;
    _learningGoal = LearningGoal.fromName(prefs.getString(_learningGoalKey));
    _username = prefs.getString(_usernameKey) ?? '';
    _timerEnabled = prefs.getBool(_timerKey) ?? true;
    _challengeMode = prefs.getBool(_challengeKey) ?? false;
    _textSize = LessonTextSize.fromName(prefs.getString(_textSizeKey));
    _theme = AppThemeVariant.fromName(prefs.getString(_themeKey));
    _difficultyFilter = Difficulty.fromName(
      prefs.getString(_difficultyFilterKey),
    );
    _pythonLevel = PythonLevel.fromName(prefs.getString(_pythonLevelKey));
    _haptics = prefs.getBool(_hapticsKey) ?? true;
    AppTheme.applyVariant(_theme);
    notifyListeners();
  }

  /// Saves the onboarding answers and marks onboarding as finished.
  Future<void> completeOnboarding({
    required int dailyGoalMinutes,
    required LearningGoal learningGoal,
    String? username,
    PythonLevel? pythonLevel,
  }) async {
    _dailyGoalMinutes = dailyGoalMinutes;
    _learningGoal = learningGoal;
    _onboardingDone = true;
    final prefs = await _prefsOrLoad();
    if (username != null) {
      _username = _cleanName(username);
      await prefs.setString(_usernameKey, _username);
    }
    await prefs.setInt(_dailyGoalKey, dailyGoalMinutes);
    await prefs.setString(_learningGoalKey, learningGoal.name);
    if (pythonLevel != null) {
      _pythonLevel = pythonLevel;
      await prefs.setString(_pythonLevelKey, pythonLevel.name);
    }
    await prefs.setBool(_onboardingDoneKey, true);
    notifyListeners();
  }

  Future<void> setPythonLevel(PythonLevel level) async {
    _pythonLevel = level;
    await (await _prefsOrLoad()).setString(_pythonLevelKey, level.name);
    notifyListeners();
  }

  Future<void> setHapticsEnabled(bool on) async {
    _haptics = on;
    await (await _prefsOrLoad()).setBool(_hapticsKey, on);
    notifyListeners();
  }

  Future<void> setDailyGoal(int minutes) async {
    _dailyGoalMinutes = minutes;
    final prefs = await _prefsOrLoad();
    await prefs.setInt(_dailyGoalKey, minutes);
    notifyListeners();
  }

  Future<void> setLearningGoal(LearningGoal goal) async {
    _learningGoal = goal;
    final prefs = await _prefsOrLoad();
    await prefs.setString(_learningGoalKey, goal.name);
    notifyListeners();
  }

  Future<void> setUsername(String name) async {
    _username = _cleanName(name);
    final prefs = await _prefsOrLoad();
    await prefs.setString(_usernameKey, _username);
    notifyListeners();
  }

  Future<void> setTimerEnabled(bool on) async {
    _timerEnabled = on;
    final prefs = await _prefsOrLoad();
    await prefs.setBool(_timerKey, on);
    notifyListeners();
  }

  Future<void> setChallengeMode(bool on) async {
    _challengeMode = on;
    final prefs = await _prefsOrLoad();
    await prefs.setBool(_challengeKey, on);
    notifyListeners();
  }

  Future<void> setTextSize(LessonTextSize size) async {
    _textSize = size;
    final prefs = await _prefsOrLoad();
    await prefs.setString(_textSizeKey, size.name);
    notifyListeners();
  }

  /// Changes the colour theme (applied immediately app-wide).
  Future<void> setThemeVariant(AppThemeVariant variant) async {
    _theme = variant;
    AppTheme.applyVariant(variant);
    final prefs = await _prefsOrLoad();
    await prefs.setString(_themeKey, variant.name);
    notifyListeners();
  }

  /// Home difficulty filter; null shows all phases.
  Future<void> setDifficultyFilter(Difficulty? filter) async {
    _difficultyFilter = filter;
    final prefs = await _prefsOrLoad();
    if (filter == null) {
      await prefs.remove(_difficultyFilterKey);
    } else {
      await prefs.setString(_difficultyFilterKey, filter.name);
    }
    notifyListeners();
  }

  static String _cleanName(String name) {
    final trimmed = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    return trimmed.length > maxUsernameLength
        ? trimmed.substring(0, maxUsernameLength)
        : trimmed;
  }

  Future<SharedPreferences> _prefsOrLoad() async =>
      _prefs ??= await SharedPreferences.getInstance();
}
