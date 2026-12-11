import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/day.dart';
import '../domain/models/topic_model.dart';
import 'progress_service.dart';

/// Where a completed topic is in its revision schedule.
class RevisionEntry {
  /// Revisions done so far (0–4).
  final int stage;

  /// When the next revision is due; null once all 4 are done (mastered).
  final DateTime? due;

  const RevisionEntry({required this.stage, required this.due});

  bool get mastered => due == null;

  Map<String, dynamic> toJson() => {
    's': stage,
    if (due != null) 'd': Day.key(due!),
  };

  static RevisionEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final stage = (json['s'] as num?)?.toInt() ?? 0;
    return RevisionEntry(stage: stage, due: Day.parse(json['d'] as String?));
  }
}

/// A topic that is due, with how overdue it is.
class DueRevision {
  final TopicModel topic;
  final RevisionEntry entry;
  final int daysOverdue;
  const DueRevision(this.topic, this.entry, this.daysOverdue);

  /// "Revision 2 of 4"
  String get label =>
      'Revision ${entry.stage + 1} of ${RevisionService.intervals.length}';
}

/// Spaced repetition: after a topic is completed its quiz comes back for
/// revision 1, 3, 7 and 14 days later.
///
/// A revision is redoing the topic's quiz while it is due. Passing (50%+)
/// moves to the next interval; failing brings it back tomorrow.
class RevisionService extends ChangeNotifier {
  static const String _entriesKey = 'pypath_revisions';
  static const String _daysKey = 'pypath_revision_days';
  static const String _countKey = 'pypath_revision_count';

  /// Days until revision 1, 2, 3 and 4.
  static const List<int> intervals = [1, 3, 7, 14];

  /// Revisions needed for the "📚 Consistent Reviewer" badge.
  static const int badgeThreshold = 10;
  static const String badgeLabel = '📚 Consistent Reviewer';

  final ProgressService progress;
  final DateTime Function() _now;

  RevisionService({required this.progress, DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  SharedPreferences? _prefs;
  final Map<String, RevisionEntry> _entries = {};
  final Set<String> _revisionDays = {};
  int _count = 0;
  bool _listening = false;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _load();
    if (!_listening) {
      progress.addListener(_sync);
      _listening = true;
    }
  }

  Future<void> reload() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.reload();
    _load();
  }

  void _load() {
    final prefs = _prefs!;
    final raw = prefs.getString(_entriesKey);
    final firstRun = raw == null;
    _entries.clear();
    if (raw != null) {
      try {
        (jsonDecode(raw) as Map).forEach((id, value) {
          final e = RevisionEntry.fromJson(value);
          if (e != null) _entries[id as String] = e;
        });
      } catch (_) {
        /* corrupt data: rebuild below */
      }
    }
    _revisionDays
      ..clear()
      ..addAll(prefs.getStringList(_daysKey) ?? const []);
    _count = prefs.getInt(_countKey) ?? 0;
    _sync(spreadNew: firstRun);
    notifyListeners();
  }

  DateTime get _today => Day.only(_now());

  /// Schedules newly completed topics and drops topics that are no longer
  /// completed (e.g. after a reset). On the very first run, topics finished
  /// before revisions existed are spread over the next week.
  void _sync({bool spreadNew = false}) {
    if (!progress.isInitialized) return;
    var changed = false;
    var spread = 0;
    for (final phase in progress.phases) {
      for (final t in phase.topics) {
        if (t.isCompleted && !_entries.containsKey(t.id)) {
          final offset = spreadNew ? spread++ % 7 : 0;
          _entries[t.id] = RevisionEntry(
            stage: 0,
            due: Day.add(_today, intervals.first + offset),
          );
          changed = true;
        }
      }
    }
    final before = _entries.length;
    _entries.removeWhere((id, _) => !progress.isTopicCompleted(id));
    if (_entries.length != before) changed = true;
    if (changed) {
      unawaited(_save());
      notifyListeners();
    }
  }

  RevisionEntry? entryFor(String topicId) => _entries[topicId];

  bool isDue(String topicId) {
    final due = _entries[topicId]?.due;
    return due != null && !due.isAfter(_today);
  }

  /// Topics due today (or overdue), most overdue first.
  List<DueRevision> get dueToday {
    final today = _today;
    final list = <DueRevision>[];
    _entries.forEach((id, e) {
      final due = e.due;
      if (due != null && !due.isAfter(today) && progress.topicExists(id)) {
        list.add(
          DueRevision(progress.topicById(id), e, Day.between(due, today)),
        );
      }
    });
    list.sort((a, b) {
      final c = b.daysOverdue.compareTo(a.daysOverdue);
      return c != 0 ? c : a.topic.id.compareTo(b.topic.id);
    });
    return list;
  }

  /// The next date something becomes due (after today), if any.
  DateTime? get nextDue {
    DateTime? next;
    final today = _today;
    for (final e in _entries.values) {
      final d = e.due;
      if (d != null && d.isAfter(today) && (next == null || d.isBefore(next))) {
        next = d;
      }
    }
    return next;
  }

  int get scheduledCount => _entries.values.where((e) => !e.mastered).length;
  int get masteredCount => _entries.values.where((e) => e.mastered).length;

  int get totalRevisions => _count;
  bool get hasBadge => _count >= badgeThreshold;

  /// Days in a row with at least one revision (separate from the learning
  /// streak). A streak that ended yesterday counts until today is over.
  int get revisionStreak {
    var d = _today;
    if (!_revisionDays.contains(Day.key(d))) d = Day.add(d, -1);
    var n = 0;
    while (_revisionDays.contains(Day.key(d))) {
      n++;
      d = Day.add(d, -1);
    }
    return n;
  }

  /// Call after any quiz on [topicId]. Counts as a revision only when the
  /// topic is due; then it is rescheduled. Returns true if it counted.
  Future<bool> recordQuiz(String topicId, int percent) async {
    final entry = _entries[topicId];
    if (entry == null || !isDue(topicId)) return false;
    final today = _today;
    RevisionEntry next;
    if (percent >= ProgressService.passPercent) {
      final stage = entry.stage + 1;
      next = RevisionEntry(
        stage: stage,
        due: stage >= intervals.length
            ? null
            : Day.add(today, intervals[stage]),
      );
    } else {
      next = RevisionEntry(stage: entry.stage, due: Day.add(today, 1));
    }
    _entries[topicId] = next;
    _count++;
    _revisionDays.add(Day.key(today));
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> reset() async {
    _entries.clear();
    _revisionDays.clear();
    _count = 0;
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.remove(_daysKey);
    await prefs.remove(_countKey);
    await prefs.setString(_entriesKey, '{}');
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(
      _entriesKey,
      jsonEncode(_entries.map((id, e) => MapEntry(id, e.toJson()))),
    );
    // Keep the last ~90 revision days (enough for any streak shown).
    final cutoff = Day.add(_today, -90);
    _revisionDays.removeWhere((k) => (Day.parse(k) ?? cutoff).isBefore(cutoff));
    await prefs.setStringList(_daysKey, _revisionDays.toList()..sort());
    await prefs.setInt(_countKey, _count);
  }

  @override
  void dispose() {
    if (_listening) progress.removeListener(_sync);
    super.dispose();
  }
}
