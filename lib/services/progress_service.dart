import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/content/phases_data.dart';
import '../data/local/progress_local.dart';
import '../domain/models/phase_model.dart';
import '../domain/models/topic_model.dart';

/// Result of finishing a quiz, used by the quiz screen to show feedback.
class QuizSubmissionResult {
  final int scorePercent;
  final bool passed;
  final bool topicNewlyCompleted;
  final bool phaseNewlyCompleted;
  final int? unlockedPhaseId;

  const QuizSubmissionResult({
    required this.scorePercent,
    required this.passed,
    required this.topicNewlyCompleted,
    required this.phaseNewlyCompleted,
    this.unlockedPhaseId,
  });
}

/// A topic together with the (hydrated) phase it belongs to.
class TopicWithPhase {
  final TopicModel topic;
  final PhaseModel phase;
  const TopicWithPhase(this.topic, this.phase);
}

/// The next goal shown on the dashboard.
class Milestone {
  final String title;
  final String subtitle;

  /// 0.0 – 1.0 progress towards this milestone.
  final double progress;

  const Milestone({
    required this.title,
    required this.subtitle,
    required this.progress,
  });
}

/// Streak details for the home header, streak sheet and dashboard.
class StreakInfo {
  /// Consecutive study days (frozen days keep the chain but don't add to it).
  final int current;

  /// Missed days that were covered by a streak freeze, newest first.
  final List<DateTime> frozenDays;

  /// True if this week's freeze has not been used yet.
  final bool freezeAvailable;

  const StreakInfo({
    required this.current,
    required this.frozenDays,
    required this.freezeAvailable,
  });
}

/// One finished quiz attempt (the last 5 per topic are kept).
class QuizAttempt {
  final int percent;
  final int correct;
  final int total;
  final DateTime date;

  /// Taken in Challenge Mode (shuffled, no hints, timer on).
  final bool challenge;

  const QuizAttempt({
    required this.percent,
    required this.correct,
    required this.total,
    required this.date,
    this.challenge = false,
  });

  Map<String, dynamic> toJson() => {
    'p': percent,
    'c': correct,
    't': total,
    'd': date.toIso8601String(),
    if (challenge) 'x': true,
  };

  static QuizAttempt? fromJson(Object? json) {
    if (json is! Map) return null;
    final p = json['p'];
    if (p is! num) return null;
    return QuizAttempt(
      percent: p.toInt(),
      correct: (json['c'] as num?)?.toInt() ?? 0,
      total: (json['t'] as num?)?.toInt() ?? 0,
      date:
          DateTime.tryParse('${json['d']}') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      challenge: json['x'] == true,
    );
  }
}

/// Minutes studied on one calendar day (for the weekly chart).
class DayStudy {
  final DateTime day;
  final int minutes;

  /// True if the learner opened a lesson/quiz that day.
  final bool studied;

  /// True if a streak freeze covered this (missed) day.
  final bool frozen;

  const DayStudy({
    required this.day,
    required this.minutes,
    required this.studied,
    required this.frozen,
  });
}

/// Keeps all learning progress (saved through [ProgressLocal]) and
/// exposes it to the UI through Provider (ChangeNotifier).
///
/// Stores: completed topics, unlocked phases, best quiz scores, bookmarks,
/// study days (for the streak) and approximate study time.
class ProgressService extends ChangeNotifier {
  /// Quiz attempts kept per topic.
  static const int quizHistoryLimit = 5;

  /// Streak badges.
  static const int weekWarriorDays = 7;
  static const int monthMasterDays = 30;

  /// How many days of per-day study time are kept.
  static const int _dailyHistoryDays = 60;

  /// Minimum quiz score (percent) needed to complete a topic.
  static const int passPercent = 50;

  /// One screen visit never counts for more than this (idle protection).
  static const Duration maxSessionDuration = Duration(minutes: 45);

  /// Clock, injectable for tests.
  final DateTime Function() _now;

  ProgressService({DateTime Function()? clock, ProgressLocal? local})
    : _now = clock ?? DateTime.now,
      _local = local ?? ProgressLocal();

  /// Where progress is saved (SharedPreferences).
  final ProgressLocal _local;

  final Set<String> _completedTopics = {};
  final Set<int> _unlockedPhases = {1};
  final Map<String, int> _quizScores = {};
  final List<String> _bookmarks = [];
  final Set<String> _studyDays = {};
  int _studySeconds = 0;
  final Map<String, int> _dailySeconds = {};
  int _bestStreak = 0;
  final Map<String, List<QuizAttempt>> _quizHistory = {};
  String? _lastTopicId;
  final List<String> _difficult = [];

  bool _initialized = false;
  bool get isInitialized => _initialized;

  /// Loads saved progress. Called by the splash screen at start-up.
  Future<void> init() async {
    await _local.open();
    _load();
  }

  /// Re-reads everything from disk (pull-to-refresh on the home screen).
  Future<void> reload() async {
    await _local.reload();
    _load();
  }

  void _load() {
    _completedTopics
      ..clear()
      ..addAll(_local.completedTopics);
    _lastTopicId = _local.lastTopic;
    _difficult
      ..clear()
      ..addAll(_local.difficultTopics);

    _unlockedPhases
      ..clear()
      ..add(1) // Phase 1 is always unlocked.
      ..addAll(_local.unlockedPhases.map(int.tryParse).whereType<int>());

    _quizScores.clear();
    final rawScores = _local.quizScoresJson;
    if (rawScores != null && rawScores.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawScores) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          if (value is num) _quizScores[key] = value.toInt();
        });
      } catch (_) {
        // Corrupted value: start with empty scores instead of crashing.
      }
    }

    _bookmarks
      ..clear()
      ..addAll(_local.bookmarks);

    _studyDays
      ..clear()
      ..addAll(_local.studyDays);

    _studySeconds = _local.studySeconds;

    _dailySeconds.clear();
    final rawDaily = _local.dailySecondsJson;
    if (rawDaily != null && rawDaily.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawDaily) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          if (value is num) _dailySeconds[key] = value.toInt();
        });
      } catch (_) {
        // Corrupted value: the chart simply starts empty.
      }
    }

    _bestStreak = _local.bestStreak;

    _quizHistory.clear();
    final rawHistory = _local.quizHistoryJson;
    if (rawHistory != null && rawHistory.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawHistory) as Map<String, dynamic>;
        decoded.forEach((id, list) {
          if (list is List) {
            _quizHistory[id] = list
                .map(QuizAttempt.fromJson)
                .whereType<QuizAttempt>()
                .toList();
          }
        });
      } catch (_) {
        // Corrupted value: history starts empty.
      }
    }

    _repairUnlockChain();
    _initialized = true;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Phases & topics
  // ---------------------------------------------------------------------------

  /// All 10 phases with live lock / completion / progress state applied.
  List<PhaseModel> get phases => PhasesData.phases.map(_hydratePhase).toList();

  PhaseModel phaseById(int phaseId) =>
      _hydratePhase(PhasesData.phases.firstWhere((p) => p.id == phaseId));

  TopicModel topicById(String topicId) {
    for (final phase in PhasesData.phases) {
      for (final topic in phase.topics) {
        if (topic.id == topicId) {
          return topic.copyWith(
            isCompleted: _completedTopics.contains(topic.id),
          );
        }
      }
    }
    throw ArgumentError('Unknown topic id: $topicId');
  }

  /// The id of the phase that contains [topicId].
  int phaseIdForTopic(String topicId) => _phaseIdForTopic(topicId);

  bool topicExists(String topicId) =>
      PhasesData.phases.any((p) => p.topics.any((t) => t.id == topicId));

  bool isTopicCompleted(String topicId) => _completedTopics.contains(topicId);

  bool isPhaseUnlocked(int phaseId) => _unlockedPhases.contains(phaseId);

  bool isPhaseCompleted(int phaseId) {
    final phase = PhasesData.phases.firstWhere((p) => p.id == phaseId);
    return phase.topics.every((t) => _completedTopics.contains(t.id));
  }

  /// Best saved quiz score for a topic, or null if never attempted.
  int? quizScore(String topicId) => _quizScores[topicId];

  Map<String, int> get allQuizScores => Map.unmodifiable(_quizScores);

  /// Last [quizHistoryLimit] attempts for a topic, newest first.
  List<QuizAttempt> quizHistory(String topicId) =>
      List.unmodifiable((_quizHistory[topicId] ?? const []).reversed);

  /// Best quiz scores across topics (highest first), for the progress card.
  List<MapEntry<TopicModel, int>> topQuizScores([int count = 3]) {
    final entries =
        _quizScores.entries
            .where((e) => topicExists(e.key))
            .map((e) => MapEntry(topicById(e.key), e.value))
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(count).toList();
  }

  int get totalTopics =>
      PhasesData.phases.fold(0, (sum, p) => sum + p.topics.length);

  int get completedTopicsCount {
    final validIds = {
      for (final p in PhasesData.phases)
        for (final t in p.topics) t.id,
    };
    return _completedTopics.where(validIds.contains).length;
  }

  int get completedPhasesCount =>
      PhasesData.phases.where((p) => isPhaseCompleted(p.id)).length;

  /// Overall progress across every topic, from 0.0 to 1.0.
  double get overallProgress {
    final total = totalTopics;
    if (total == 0) return 0;
    return completedTopicsCount / total;
  }

  int get overallProgressPercent => (overallProgress * 100).round();

  double get averageQuizScore {
    if (_quizScores.isEmpty) return 0;
    final sum = _quizScores.values.fold<int>(0, (a, b) => a + b);
    return sum / _quizScores.length;
  }

  // ---------------------------------------------------------------------------
  // Dashboard: streak, time, milestone
  // ---------------------------------------------------------------------------

  /// Current streak with the freeze rule applied:
  /// - today not studied yet does not break the streak;
  /// - a single missed day is covered by a freeze, max 1 freeze per
  ///   calendar week (Mon–Sun) of the missed day;
  /// - two missed days in a row always break the streak.
  StreakInfo get streakInfo {
    final today = _dateOnly(_now());
    final frozen = <DateTime>[];
    var streak = 0;

    if (_studyDays.isNotEmpty) {
      var day = _studyDays.contains(_dayKey(today))
          ? today
          : _addDays(today, -1);
      while (true) {
        if (_studyDays.contains(_dayKey(day))) {
          streak++;
          day = _addDays(day, -1);
          continue;
        }
        final before = _addDays(day, -1);
        final canFreeze =
            _studyDays.contains(_dayKey(before)) &&
            !frozen.any((f) => _sameWeek(f, day));
        if (!canFreeze) break;
        frozen.add(day);
        day = before;
      }
    }

    return StreakInfo(
      current: streak,
      frozenDays: List.unmodifiable(frozen),
      freezeAvailable: !frozen.any((f) => _sameWeek(f, today)),
    );
  }

  /// Consecutive study days (freeze rule included).
  int get currentStreak => streakInfo.current;

  /// Longest run of consecutive study days ever (no freezes).
  int get longestStreak {
    if (_studyDays.isEmpty) return 0;
    final days = _studyDays.map(DateTime.parse).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = days[i].difference(days[i - 1]).inDays;
      run = gap == 1 ? run + 1 : 1;
      if (run > best) best = run;
    }
    return best;
  }

  /// Best streak record (saved, so it survives a broken streak).
  int get bestStreak => [
    _bestStreak,
    currentStreak,
    longestStreak,
  ].reduce((a, b) => a > b ? a : b);

  /// "Week Warrior" (7+ days) / "Month Master" (30+ days), else null.
  String? get streakBadge {
    final s = currentStreak;
    if (s >= monthMasterDays) return 'Month Master!';
    if (s >= weekWarriorDays) return 'Week Warrior!';
    return null;
  }

  /// The last 7 days (oldest first, today last) for the weekly chart.
  List<DayStudy> get lastSevenDays {
    final today = _dateOnly(_now());
    final frozen = streakInfo.frozenDays.map(_dayKey).toSet();
    return List.generate(7, (i) {
      final day = _addDays(today, i - 6);
      final key = _dayKey(day);
      final seconds = _dailySeconds[key] ?? 0;
      return DayStudy(
        day: day,
        minutes: (seconds / 60).round(),
        studied: _studyDays.contains(key),
        frozen: frozen.contains(key),
      );
    });
  }

  /// Minutes studied today.
  int get minutesToday => ((_dailySeconds[_dayKey(_now())] ?? 0) / 60).floor();

  /// The phase the learner is working on: first unlocked phase that is not
  /// complete (or the last phase when everything is done).
  PhaseModel get currentPhase {
    final all = phases;
    for (final phase in all) {
      if (!phase.isLocked && !phase.isCompleted) return phase;
    }
    return all.last;
  }

  bool get studiedToday => _studyDays.contains(_dayKey(_now()));

  int get totalStudyDays => _studyDays.length;

  /// Approximate time spent on lessons and quizzes.
  Duration get timeSpent => Duration(seconds: _studySeconds);

  /// Human-friendly time, e.g. "2h 15m" or "12m".
  String get timeSpentLabel {
    final d = timeSpent;
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m';
    return d.inSeconds > 0 ? '<1m' : '0m';
  }

  /// The next goal: finish the current phase (or "all done").
  Milestone get nextMilestone {
    for (final phase in phases) {
      if (!phase.isCompleted) {
        final left = phase.totalTopics - phase.completedTopics;
        return Milestone(
          title: 'Complete Phase ${phase.id}: ${phase.title}',
          subtitle: phase.isLocked
              ? 'Unlocks after Phase ${phase.id - 1}'
              : '$left topic${left == 1 ? '' : 's'} to go'
                    '${phase.id < PhasesData.phases.length ? ' • unlocks Phase ${phase.id + 1}' : ''}',
          progress: phase.progress,
        );
      }
    }
    return const Milestone(
      title: 'PyPath complete! 🎓',
      subtitle: 'You finished all 10 phases. Time to apply!',
      progress: 1,
    );
  }

  /// Marks today as a study day (call when the learner opens a lesson).
  Future<void> recordStudyActivity() async {
    final key = _dayKey(_now());
    if (_studyDays.add(key)) {
      await _local.saveStudyDays(_studyDays.toList());
      await _saveBestStreak();
      notifyListeners();
    }
  }

  /// Adds time spent on a screen (capped per session to ignore idle time).
  Future<void> addStudyTime(Duration duration) async {
    if (duration <= Duration.zero) return;
    final capped = duration > maxSessionDuration
        ? maxSessionDuration
        : duration;
    _studySeconds += capped.inSeconds;
    final todayKey = _dayKey(_now());
    _dailySeconds[todayKey] = (_dailySeconds[todayKey] ?? 0) + capped.inSeconds;
    _pruneDailySeconds();
    await _local.saveStudySeconds(_studySeconds);
    await _local.saveDailySecondsJson(jsonEncode(_dailySeconds));
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Bookmarks
  // ---------------------------------------------------------------------------

  bool isBookmarked(String topicId) => _bookmarks.contains(topicId);

  /// Bookmarked topics, most recent first (unknown ids are skipped).
  List<TopicWithPhase> get bookmarkedTopics => _bookmarks.reversed
      .where(topicExists)
      .map(
        (id) => TopicWithPhase(topicById(id), phaseById(phaseIdForTopic(id))),
      )
      .toList();

  int get bookmarkCount => _bookmarks.where(topicExists).length;

  /// Adds or removes a bookmark. Returns true if the topic is now bookmarked.
  Future<bool> toggleBookmark(String topicId) async {
    final nowBookmarked = !_bookmarks.remove(topicId);
    if (nowBookmarked) _bookmarks.add(topicId);
    await _local.saveBookmarks(_bookmarks);
    notifyListeners();
    return nowBookmarked;
  }

  // ---------------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------------

  /// Finds topics whose title (or phase title) contains every word of [query].
  /// Title matches are ranked first.
  List<TopicWithPhase> searchTopics(String query) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return const [];

    final titleHits = <TopicWithPhase>[];
    final otherHits = <TopicWithPhase>[];
    for (final phase in phases) {
      final phaseTitle = phase.title.toLowerCase();
      for (final topic in phase.topics) {
        final title = topic.title.toLowerCase();
        final haystack = '$title $phaseTitle';
        if (!words.every(haystack.contains)) continue;
        final hit = TopicWithPhase(topic, phase);
        if (words.every(title.contains)) {
          titleHits.add(hit);
        } else {
          otherHits.add(hit);
        }
      }
    }
    return [...titleHits, ...otherHits];
  }

  // ---------------------------------------------------------------------------
  // Last topic & "difficult" review list
  // ---------------------------------------------------------------------------

  /// The topic opened most recently (for "Continue Learning").
  TopicModel? get lastTopic {
    final id = _lastTopicId;
    return id != null && topicExists(id) ? topicById(id) : null;
  }

  /// Topic to continue with: the last one opened if unfinished, otherwise
  /// the next unfinished topic of the current phase.
  TopicModel get continueTopic {
    final last = lastTopic;
    if (last != null &&
        !last.isCompleted &&
        isPhaseUnlocked(_phaseIdForTopic(last.id))) {
      return last;
    }
    final phase = currentPhase;
    return phase.topics.firstWhere(
      (t) => !t.isCompleted,
      orElse: () => phase.topics.first,
    );
  }

  Future<void> setLastTopic(String topicId) async {
    if (_lastTopicId == topicId) return;
    _lastTopicId = topicId;
    await _local.saveLastTopic(topicId);
    notifyListeners();
  }

  bool isDifficult(String topicId) => _difficult.contains(topicId);

  /// Topics marked "difficult", most recent first.
  List<TopicWithPhase> get difficultTopics => _difficult.reversed
      .where(topicExists)
      .map(
        (id) => TopicWithPhase(topicById(id), phaseById(_phaseIdForTopic(id))),
      )
      .toList();

  int get difficultCount => _difficult.where(topicExists).length;

  /// Adds / removes a topic from the review list. Returns the new state.
  Future<bool> toggleDifficult(String topicId) async {
    final marked = !_difficult.remove(topicId);
    if (marked) _difficult.add(topicId);
    await _local.saveDifficultTopics(_difficult);
    notifyListeners();
    return marked;
  }

  // ---------------------------------------------------------------------------
  // Completion & quizzes
  // ---------------------------------------------------------------------------

  /// Marks a topic complete and unlocks the next phase when its phase is done.
  /// Returns the id of a newly unlocked phase, if any.
  Future<int?> markTopicCompleted(String topicId) async {
    if (_completedTopics.contains(topicId)) return null;
    _completedTopics.add(topicId);
    _studyDays.add(_dayKey(_now()));
    final unlocked = _unlockNextIfPhaseDone(_phaseIdForTopic(topicId));
    await _save();
    notifyListeners();
    return unlocked;
  }

  /// Saves a quiz result (keeping the best score). A passing score also
  /// completes the topic and may complete/unlock phases.
  Future<QuizSubmissionResult> submitQuiz({
    required String topicId,
    required int correctAnswers,
    required int totalQuestions,
    bool challenge = false,
  }) async {
    final percent = totalQuestions == 0
        ? 100
        : ((correctAnswers / totalQuestions) * 100).round();
    final passed = percent >= passPercent;

    final previousBest = _quizScores[topicId];
    if (previousBest == null || percent > previousBest) {
      _quizScores[topicId] = percent;
    }
    _studyDays.add(_dayKey(_now()));

    final attempts = _quizHistory.putIfAbsent(topicId, () => [])
      ..add(
        QuizAttempt(
          percent: percent,
          correct: correctAnswers,
          total: totalQuestions,
          date: _now(),
          challenge: challenge,
        ),
      );
    if (attempts.length > quizHistoryLimit) {
      attempts.removeRange(0, attempts.length - quizHistoryLimit);
    }

    final phaseId = _phaseIdForTopic(topicId);
    final phaseWasCompleted = isPhaseCompleted(phaseId);

    var topicNewlyCompleted = false;
    int? unlockedPhaseId;

    if (passed && !_completedTopics.contains(topicId)) {
      _completedTopics.add(topicId);
      topicNewlyCompleted = true;
      unlockedPhaseId = _unlockNextIfPhaseDone(phaseId);
    }

    final phaseNewlyCompleted = !phaseWasCompleted && isPhaseCompleted(phaseId);

    await _save();
    notifyListeners();

    return QuizSubmissionResult(
      scorePercent: percent,
      passed: passed,
      topicNewlyCompleted: topicNewlyCompleted,
      phaseNewlyCompleted: phaseNewlyCompleted,
      unlockedPhaseId: unlockedPhaseId,
    );
  }

  /// Wipes learning progress (topics, scores, unlocks, streak, time).
  /// Bookmarks (and notes, stored elsewhere) are kept. Phase 1 stays unlocked.
  Future<void> resetProgress() async {
    _completedTopics.clear();
    _quizScores.clear();
    _studyDays.clear();
    _studySeconds = 0;
    _dailySeconds.clear();
    _bestStreak = 0;
    _quizHistory.clear();
    _unlockedPhases
      ..clear()
      ..add(1);
    await _local.clearProgress();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  PhaseModel _hydratePhase(PhaseModel phase) {
    final topics = phase.topics
        .map((t) => t.copyWith(isCompleted: _completedTopics.contains(t.id)))
        .toList();
    final done = topics.where((t) => t.isCompleted).length;
    final progress = topics.isEmpty ? 0.0 : done / topics.length;
    return phase.copyWith(
      topics: topics,
      isLocked: !_unlockedPhases.contains(phase.id),
      isCompleted: topics.isNotEmpty && done == topics.length,
      progress: progress,
    );
  }

  int _phaseIdForTopic(String topicId) {
    for (final phase in PhasesData.phases) {
      if (phase.topics.any((t) => t.id == topicId)) return phase.id;
    }
    throw ArgumentError('Unknown topic id: $topicId');
  }

  /// If [phaseId] is fully complete, unlock the following phase.
  int? _unlockNextIfPhaseDone(int phaseId) {
    if (!isPhaseCompleted(phaseId)) return null;
    final nextId = phaseId + 1;
    final exists = PhasesData.phases.any((p) => p.id == nextId);
    if (exists && !_unlockedPhases.contains(nextId)) {
      _unlockedPhases.add(nextId);
      return nextId;
    }
    return null;
  }

  /// Makes sure every phase after a completed phase is unlocked, in case
  /// saved data and course content ever get out of sync. Never re-locks.
  void _repairUnlockChain() {
    for (final phase in PhasesData.phases) {
      if (_unlockedPhases.contains(phase.id) && isPhaseCompleted(phase.id)) {
        _unlockedPhases.add(phase.id + 1);
      }
    }
    _unlockedPhases.removeWhere(
      (id) => !PhasesData.phases.any((p) => p.id == id),
    );
    _unlockedPhases.add(1);
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Calendar-safe day arithmetic (no DST hour drift).
  static DateTime _addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  /// Monday of the week containing [d].
  static DateTime _weekStart(DateTime d) =>
      _addDays(_dateOnly(d), DateTime.monday - d.weekday);

  static bool _sameWeek(DateTime a, DateTime b) =>
      _weekStart(a) == _weekStart(b);

  void _pruneDailySeconds() {
    final cutoff = _dayKey(_addDays(_dateOnly(_now()), -_dailyHistoryDays));
    // Keys are yyyy-MM-dd, so string comparison is date order.
    _dailySeconds.removeWhere((key, _) => key.compareTo(cutoff) < 0);
  }

  Future<void> _saveBestStreak() async {
    final best = bestStreak;
    if (best != _bestStreak) {
      _bestStreak = best;
      await _local.saveBestStreak(_bestStreak);
    }
  }

  static String _dayKey(DateTime d) {
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  Future<void> _save() async {
    await _local.saveCompletedTopics(_completedTopics.toList());
    await _local.saveUnlockedPhases(
      _unlockedPhases.map((id) => id.toString()).toList(),
    );
    await _local.saveQuizScoresJson(jsonEncode(_quizScores));
    await _local.saveQuizHistoryJson(
      jsonEncode(
        _quizHistory.map(
          (id, list) => MapEntry(id, list.map((a) => a.toJson()).toList()),
        ),
      ),
    );
    await _local.saveStudyDays(_studyDays.toList());
    await _saveBestStreak();
  }
}
