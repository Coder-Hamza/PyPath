import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Why a quiz question was reported.
enum ReportReason {
  wrongAnswer('The marked answer is wrong'),
  unclear('The question is unclear'),
  typo('Typo or formatting problem'),
  other('Something else');

  final String label;
  const ReportReason(this.label);

  static ReportReason fromName(String? name) =>
      values.firstWhere((r) => r.name == name, orElse: () => other);
}

/// A "Report a problem" entry for a quiz question (kept on the device).
class ProblemReport {
  final String id;
  final String topicId;
  final String question;
  final ReportReason reason;
  final String note;
  final DateTime date;

  const ProblemReport({
    required this.id,
    required this.topicId,
    required this.question,
    required this.reason,
    this.note = '',
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'topic': topicId,
    'q': question,
    'r': reason.name,
    if (note.isNotEmpty) 'n': note,
    'd': date.toIso8601String(),
  };

  static ProblemReport? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'], q = json['q'], topic = json['topic'];
    if (id is! String || q is! String || topic is! String) return null;
    return ProblemReport(
      id: id,
      topicId: topic,
      question: q,
      reason: ReportReason.fromName(json['r'] as String?),
      note: (json['n'] as String?) ?? '',
      date: DateTime.tryParse(json['d'] as String? ?? '') ?? DateTime.now(),
    );
  }

  /// One line of the plain-text export.
  String toText() =>
      '[$topicId] ${reason.label}${note.isEmpty ? '' : ' — $note'}\n  Q: $question';
}

/// Stores "Report a problem" entries locally (viewable in Settings).
class ReportService extends ChangeNotifier {
  static const String _key = 'pypath_problem_reports';
  static const int maxNoteLength = 300;

  final DateTime Function() _now;
  ReportService({DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  SharedPreferences? _prefs;
  final List<ProblemReport> _reports = [];
  int _seq = 0;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _reports.clear();
    final raw = _prefs!.getString(_key);
    if (raw != null) {
      try {
        for (final item in jsonDecode(raw) as List) {
          final r = ProblemReport.fromJson(item);
          if (r != null) _reports.add(r);
        }
      } catch (_) {
        /* corrupt data */
      }
    }
    notifyListeners();
  }

  /// Newest first.
  List<ProblemReport> get reports => _reports.reversed.toList();
  int get count => _reports.length;

  bool isReported(String topicId, String question) =>
      _reports.any((r) => r.topicId == topicId && r.question == question);

  Future<ProblemReport> add({
    required String topicId,
    required String question,
    required ReportReason reason,
    String note = '',
  }) async {
    final now = _now();
    final trimmed = note.trim();
    final report = ProblemReport(
      id: '${now.microsecondsSinceEpoch}_${_seq++}',
      topicId: topicId,
      question: question,
      reason: reason,
      note: trimmed.length > maxNoteLength
          ? trimmed.substring(0, maxNoteLength)
          : trimmed,
      date: now,
    );
    _reports.add(report);
    await _save();
    notifyListeners();
    return report;
  }

  Future<void> remove(String id) async {
    _reports.removeWhere((r) => r.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> clear() async {
    _reports.clear();
    await _save();
    notifyListeners();
  }

  /// All reports as text (to share with the app author).
  String exportText() => [
    'PyPath — reported quiz problems (${_reports.length})',
    for (final r in reports) r.toText(),
  ].join('\n\n');

  Future<void> _save() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_reports.map((r) => r.toJson()).toList()),
    );
  }
}
