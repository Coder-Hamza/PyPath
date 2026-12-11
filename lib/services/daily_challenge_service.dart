import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/day.dart';
import '../data/content/challenge_bank.dart';
import '../data/content/glossary_data.dart';
import '../data/content/phases_data.dart';
import '../domain/models/daily_challenge.dart';
import '../domain/models/topic_model.dart';
import 'progress_service.dart';

/// One day in the challenge history strip.
class ChallengeDay {
  final DateTime day;
  final ChallengeRecord? record;
  const ChallengeDay(this.day, this.record);
  bool get done => record != null;
}

/// A new challenge every day at midnight (chosen from the date, so it is
/// the same all day and needs no internet).
///
/// Types rotate in shuffled blocks of four days: every 4-day block has all
/// four types and the same type never appears two days in a row.
class DailyChallengeService extends ChangeNotifier {
  static const String _recordsKey = 'pypath_daily_challenges';
  static const String _xpKey = 'pypath_challenge_xp';

  static const int xpPerChallenge = 10;
  static const int streakBonusXp = 50;
  static const int streakBonusEvery = 7;
  static const int quizQuestionCount = 5;
  static const int _keepDays = 60;

  final ProgressService? progress;
  final DateTime Function() _now;

  DailyChallengeService({this.progress, DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  SharedPreferences? _prefs;
  final Map<String, ChallengeRecord> _records = {};
  int _totalXp = 0;
  DailyChallenge? _cached;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _load();
  }

  Future<void> reload() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.reload();
    _load();
  }

  void _load() {
    _records.clear();
    final raw = _prefs!.getString(_recordsKey);
    if (raw != null) {
      try {
        for (final item in jsonDecode(raw) as List) {
          final r = ChallengeRecord.fromJson(item);
          if (r != null) _records[r.dayKey] = r;
        }
      } catch (_) {
        /* corrupt data: start fresh */
      }
    }
    _totalXp =
        _prefs!.getInt(_xpKey) ?? _records.values.fold(0, (s, r) => s + r.xp);
    _cached = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Today
  // ---------------------------------------------------------------------------

  DateTime get _today => Day.only(_now());

  DailyChallenge get today {
    final key = Day.key(_today);
    if (_cached?.dayKey != key) _cached = challengeFor(_today);
    return _cached!;
  }

  ChallengeRecord? get todayRecord => _records[Day.key(_today)];
  bool get completedToday => todayRecord != null;

  /// Builds the challenge for [day] from the learner's completed topics.
  DailyChallenge challengeFor(DateTime day) {
    final completed = <TopicModel>[
      for (final p in PhasesData.phases)
        for (final t in p.topics)
          if (progress?.isTopicCompleted(t.id) ?? false) t,
    ];
    return generate(day, completedTopics: completed);
  }

  /// The challenge type for [day] (pure; see the class docs).
  static ChallengeType typeFor(DateTime day) {
    final n = Day.between(DateTime(2024, 1, 1), day);
    final block = n ~/ 4;
    final perm = _blockOrder(block);
    if (block > 0 && perm[0] == _blockOrder(block - 1)[3]) {
      final t = perm[0];
      perm[0] = perm[1];
      perm[1] = t;
    }
    return perm[n % 4];
  }

  static List<ChallengeType> _blockOrder(int block) =>
      List.of(ChallengeType.values)..shuffle(Random(block * 7919 + 17));

  /// Builds a challenge for [day]. Quiz questions come from
  /// [completedTopics] (topped up from Phase 1 when fewer than 5 exist).
  static DailyChallenge generate(
    DateTime day, {
    List<TopicModel> completedTopics = const [],
  }) {
    final rnd = Random(Day.seed(day));
    final type = typeFor(day);
    final key = Day.key(day);
    switch (type) {
      case ChallengeType.quiz:
        ChallengeQuestion convert(TopicModel t, int i) {
          final q = t.quiz[i];
          return ChallengeQuestion(
            prompt: q.question,
            code: q.code,
            options: q.options,
            correctIndex: q.correctAnswerIndex,
            explanation: q.explanation,
            topicId: t.id,
          );
        }
        List<ChallengeQuestion> pick(List<TopicModel> topics) {
          final pool = [
            for (final t in topics)
              for (var i = 0; i < t.quiz.length; i++) (t, i),
          ]..shuffle(rnd);
          return [for (final (t, i) in pool) convert(t, i)];
        }
        final questions = pick(completedTopics);
        if (questions.length < quizQuestionCount) {
          final ids = completedTopics.map((t) => t.id).toSet();
          final extra = pick(
            PhasesData.phases.first.topics
                .where((t) => !ids.contains(t.id))
                .toList(),
          );
          questions.addAll(extra.take(quizQuestionCount - questions.length));
        }
        return DailyChallenge(
          dayKey: key,
          type: type,
          questions: questions.take(quizQuestionCount).toList(),
        );
      case ChallengeType.codeReading:
        final bank = ChallengeBank.codeReading;
        return DailyChallenge(
          dayKey: key,
          type: type,
          questions: [bank[rnd.nextInt(bank.length)]],
        );
      case ChallengeType.bugFix:
        final bank = ChallengeBank.bugFix;
        return DailyChallenge(
          dayKey: key,
          type: type,
          questions: [bank[rnd.nextInt(bank.length)]],
        );
      case ChallengeType.conceptRecall:
        final terms = GlossaryData.terms;
        return DailyChallenge(
          dayKey: key,
          type: type,
          term: terms[rnd.nextInt(terms.length)],
        );
    }
  }

  // ---------------------------------------------------------------------------
  // Results
  // ---------------------------------------------------------------------------

  /// Records today's challenge as done (+10 XP; +50 on every 7th day in a
  /// row). Completing twice in a day returns the first record.
  Future<ChallengeRecord> complete({
    required int correct,
    required int total,
  }) async {
    final existing = todayRecord;
    if (existing != null) return existing;
    final key = Day.key(_today);
    final streakBefore = _streakEndingAt(Day.add(_today, -1));
    final bonus = (streakBefore + 1) % streakBonusEvery == 0;
    final record = ChallengeRecord(
      dayKey: key,
      type: today.type,
      correct: correct,
      total: total,
      xp: xpPerChallenge + (bonus ? streakBonusXp : 0),
      bonus: bonus,
    );
    _records[key] = record;
    _totalXp += record.xp;
    _prune();
    await _save();
    notifyListeners();
    return record;
  }

  /// Days in a row with a finished challenge, up to today (a streak that
  /// ended yesterday still counts until today is over).
  int get streak {
    final today = _today;
    return completedToday
        ? _streakEndingAt(today)
        : _streakEndingAt(Day.add(today, -1));
  }

  int _streakEndingAt(DateTime day) {
    var n = 0;
    var d = day;
    while (_records.containsKey(Day.key(d))) {
      n++;
      d = Day.add(d, -1);
    }
    return n;
  }

  /// All XP earned from daily challenges.
  int get totalXp => _totalXp;

  int get completedCount => _records.length;

  /// The last 7 days, oldest first, ending today.
  List<ChallengeDay> get lastSevenDays {
    final today = _today;
    return [
      for (var i = 6; i >= 0; i--)
        ChallengeDay(Day.add(today, -i), _records[Day.key(Day.add(today, -i))]),
    ];
  }

  Future<void> reset() async {
    _records.clear();
    _totalXp = 0;
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.remove(_recordsKey);
    await prefs.remove(_xpKey);
    notifyListeners();
  }

  void _prune() {
    final cutoff = Day.add(_today, -_keepDays);
    _records.removeWhere((k, _) => (Day.parse(k) ?? cutoff).isBefore(cutoff));
  }

  Future<void> _save() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final list = _records.values.toList()
      ..sort((a, b) => a.dayKey.compareTo(b.dayKey));
    await prefs.setString(
      _recordsKey,
      jsonEncode(list.map((r) => r.toJson()).toList()),
    );
    await prefs.setInt(_xpKey, _totalXp);
  }
}
