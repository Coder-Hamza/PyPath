import 'package:flutter/material.dart';

import 'glossary_term.dart';

/// The four kinds of daily challenge.
enum ChallengeType {
  quiz('Quiz Challenge', '🧠', 'Answer 5 questions from topics you finished'),
  codeReading('Code Reading', '👀', 'Read the code — what does it print?'),
  conceptRecall('Concept Recall', '💭', 'Explain a term in your own words'),
  bugFix('Bug Fix', '🐛', 'Spot the bug and pick the right fix');

  final String label;
  final String emoji;
  final String description;
  const ChallengeType(this.label, this.emoji, this.description);

  IconData get icon => switch (this) {
    ChallengeType.quiz => Icons.quiz_rounded,
    ChallengeType.codeReading => Icons.code_rounded,
    ChallengeType.conceptRecall => Icons.lightbulb_rounded,
    ChallengeType.bugFix => Icons.bug_report_rounded,
  };

  Color get color => switch (this) {
    ChallengeType.quiz => const Color(0xFFB388FF),
    ChallengeType.codeReading => const Color(0xFF00D4FF),
    ChallengeType.conceptRecall => const Color(0xFFFFC857),
    ChallengeType.bugFix => const Color(0xFFFF5370),
  };

  static ChallengeType? fromName(String? name) {
    for (final t in values) {
      if (t.name == name) return t;
    }
    return null;
  }
}

/// One multiple-choice question inside a challenge (quiz, code reading and
/// bug fix challenges are all lists of these).
class ChallengeQuestion {
  /// e.g. "What does this code print?"
  final String prompt;

  /// Code shown above the options ('' for none).
  final String code;

  final List<String> options;
  final int correctIndex;
  final String explanation;

  /// Options are code (rendered in a monospace font).
  final bool optionsAreCode;

  /// Topic the question relates to (optional).
  final String? topicId;

  const ChallengeQuestion({
    required this.prompt,
    this.code = '',
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.optionsAreCode = false,
    this.topicId,
  });

  String get correctAnswer => options[correctIndex];
}

/// Today's challenge: generated deterministically from the date.
class DailyChallenge {
  /// 'yyyy-mm-dd'
  final String dayKey;
  final ChallengeType type;

  /// For quiz / code reading / bug fix.
  final List<ChallengeQuestion> questions;

  /// For concept recall.
  final GlossaryTerm? term;

  const DailyChallenge({
    required this.dayKey,
    required this.type,
    this.questions = const [],
    this.term,
  });

  String get title => type.label;
}

/// A finished daily challenge (stored for the history).
class ChallengeRecord {
  final String dayKey;
  final ChallengeType type;
  final int correct;
  final int total;

  /// XP earned (10, plus a 50 bonus on every 7th day in a row).
  final int xp;
  final bool bonus;

  const ChallengeRecord({
    required this.dayKey,
    required this.type,
    required this.correct,
    required this.total,
    required this.xp,
    this.bonus = false,
  });

  Map<String, dynamic> toJson() => {
    'd': dayKey,
    't': type.name,
    'c': correct,
    'n': total,
    'x': xp,
    if (bonus) 'b': true,
  };

  static ChallengeRecord? fromJson(Object? json) {
    if (json is! Map) return null;
    final type = ChallengeType.fromName(json['t'] as String?);
    final day = json['d'];
    if (type == null || day is! String) return null;
    return ChallengeRecord(
      dayKey: day,
      type: type,
      correct: (json['c'] as num?)?.toInt() ?? 0,
      total: (json['n'] as num?)?.toInt() ?? 0,
      xp: (json['x'] as num?)?.toInt() ?? 0,
      bonus: json['b'] == true,
    );
  }
}
