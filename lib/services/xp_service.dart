import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/xp_level.dart';
import 'daily_challenge_service.dart';
import 'progress_service.dart';

/// Where the XP came from.
class XpBreakdown {
  final int topics;
  final int quizzes;
  final int phases;
  final int streaks;
  final int challenges;

  const XpBreakdown({
    this.topics = 0,
    this.quizzes = 0,
    this.phases = 0,
    this.streaks = 0,
    this.challenges = 0,
  });

  int get total => topics + quizzes + phases + streaks + challenges;
}

/// XP & levels.
///
/// Learning XP is *derived* from saved progress, so it can never be farmed
/// by retaking a quiz and always matches what you have done:
/// * completed topic: +20
/// * best quiz score per topic: 50%+ → +10, 80%+ → +20, 100% → +30
/// * completed phase: +100
/// * every 7 days of your best learning streak: +50
///
/// Daily challenges add their own XP (+10 each, +50 for 7 days in a row).
class XpService extends ChangeNotifier {
  static const String _seenLevelKey = 'pypath_xp_seen_level';

  static const int topicXp = 20;
  static const int phaseXp = 100;
  static const int streakXp = 50;
  static const int streakDays = 7;

  /// XP for a quiz score (the best score per topic counts).
  static int quizXp(int? percent) {
    if (percent == null) return 0;
    if (percent >= 100) return 30;
    if (percent >= 80) return 20;
    if (percent >= 50) return 10;
    return 0;
  }

  final ProgressService progress;
  final DailyChallengeService? challenges;

  XpService({required this.progress, this.challenges}) {
    progress.addListener(_onChange);
    challenges?.addListener(_onChange);
  }

  SharedPreferences? _prefs;
  bool _initialized = false;
  int _seenLevel = 0;

  bool get isInitialized => _initialized;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final saved = _prefs!.getInt(_seenLevelKey);
    // First run: don't celebrate levels earned before XP existed.
    _seenLevel = saved ?? level.index;
    if (saved == null) await _prefs!.setInt(_seenLevelKey, _seenLevel);
    _initialized = true;
    notifyListeners();
  }

  XpBreakdown get breakdown {
    var quizzes = 0;
    for (final score in progress.allQuizScores.values) {
      quizzes += quizXp(score);
    }
    return XpBreakdown(
      topics: progress.completedTopicsCount * topicXp,
      quizzes: quizzes,
      phases: progress.completedPhasesCount * phaseXp,
      streaks: (progress.bestStreak ~/ streakDays) * streakXp,
      challenges: challenges?.totalXp ?? 0,
    );
  }

  int get totalXp => breakdown.total;

  XpLevel get level => XpLevel.forXp(totalXp);

  /// A level reached since the last celebration (null when nothing new).
  XpLevel? get pendingLevelUp {
    if (!_initialized) return null;
    final l = level;
    return l.index > _seenLevel ? l : null;
  }

  /// Call after showing the level-up animation.
  Future<void> acknowledgeLevelUp() async {
    _seenLevel = level.index;
    await (_prefs ?? await SharedPreferences.getInstance()).setInt(
      _seenLevelKey,
      _seenLevel,
    );
    notifyListeners();
  }

  void _onChange() {
    // After a reset the level can drop: celebrate again when re-reached.
    if (_initialized && level.index < _seenLevel) {
      _seenLevel = level.index;
      _prefs?.setInt(_seenLevelKey, _seenLevel);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    progress.removeListener(_onChange);
    challenges?.removeListener(_onChange);
    super.dispose();
  }
}
