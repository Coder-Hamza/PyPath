import 'package:flutter_test/flutter_test.dart';
import 'package:pypath/domain/models/phase_model.dart';
import 'package:pypath/domain/models/quiz_model.dart';

/// Shared content-quality rules for every topic in a phase.
/// Used by content_test.dart (and by per-phase checks while writing content).
void checkPhaseContent(PhaseModel phase, {required int expectedTopics}) {
  expect(
    phase.topics.length,
    expectedTopics,
    reason: 'Phase ${phase.id} should have $expectedTopics topics',
  );

  for (var i = 0; i < phase.topics.length; i++) {
    final t = phase.topics[i];
    final where = 'Phase ${phase.id} / ${t.id} "${t.title}"';

    expect(
      t.id,
      'p${phase.id}_t${i + 1}',
      reason: '$where: id must be sequential',
    );
    expect(t.content.trim(), isNotEmpty, reason: '$where: concept missing');
    expect(t.analogy.trim(), isNotEmpty, reason: '$where: analogy missing');
    expect(t.whyImportant.trim(), isNotEmpty, reason: '$where: why missing');

    expect(
      t.examples.length,
      greaterThanOrEqualTo(2),
      reason: '$where: needs 2+ examples',
    );
    for (final e in t.examples) {
      expect(e.title.trim(), isNotEmpty, reason: '$where: example title');
      expect(e.code.trim(), isNotEmpty, reason: '$where: example code');
    }

    expect(
      t.mistakes.length,
      greaterThanOrEqualTo(3),
      reason: '$where: needs 3 mistakes',
    );
    for (final m in t.mistakes) {
      expect(
        m.wrongCode.trim(),
        isNotEmpty,
        reason: '$where: mistake wrong code',
      );
      expect(
        m.correctCode.trim(),
        isNotEmpty,
        reason: '$where: mistake correct code',
      );
      expect(
        m.explanation.trim(),
        isNotEmpty,
        reason: '$where: mistake explanation',
      );
    }

    expect(
      t.summary.length,
      inInclusiveRange(1, 5),
      reason: '$where: summary 1-5 points',
    );

    expect(
      t.quiz.length,
      greaterThanOrEqualTo(4),
      reason: '$where: needs 4+ questions',
    );
    final conceptual = t.quiz
        .where((q) => q.type == QuizType.conceptual)
        .length;
    final practical = t.quiz.where((q) => q.type == QuizType.practical).length;
    expect(
      conceptual,
      greaterThanOrEqualTo(2),
      reason: '$where: 2+ conceptual questions',
    );
    expect(
      practical,
      greaterThanOrEqualTo(2),
      reason: '$where: 2+ practical questions',
    );

    for (final q in t.quiz) {
      final qWhere = '$where: "${q.question}"';
      expect(q.options.length, 4, reason: '$qWhere must have 4 options');
      expect(
        q.options.toSet().length,
        4,
        reason: '$qWhere has duplicate options',
      );
      expect(q.correctAnswerIndex, inInclusiveRange(0, 3), reason: qWhere);
      expect(q.hint.trim(), isNotEmpty, reason: '$qWhere needs a hint');
      expect(
        q.explanation.trim(),
        isNotEmpty,
        reason: '$qWhere needs explanation',
      );
      if (q.type == QuizType.practical) {
        expect(
          q.code.trim(),
          isNotEmpty,
          reason: '$qWhere practical needs code',
        );
      }
    }
  }
}
