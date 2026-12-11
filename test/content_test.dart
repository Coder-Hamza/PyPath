import 'package:flutter_test/flutter_test.dart';
import 'package:pypath/data/content/phases_data.dart';

import 'content_rules.dart';

/// Expected topic count per phase (from the curriculum spec).
const expectedTopicCounts = {
  1: 10,
  2: 8,
  3: 7,
  4: 6,
  5: 6,
  6: 6,
  7: 7,
  8: 6,
  9: 8,
  10: 10,
};

void main() {
  test('there are exactly 10 phases with ids 1..10', () {
    expect(
      PhasesData.phases.map((p) => p.id).toList(),
      List.generate(10, (i) => i + 1),
    );
  });

  for (final phase in PhasesData.phases) {
    test('Phase ${phase.id} "${phase.title}" meets the content rules', () {
      checkPhaseContent(phase, expectedTopics: expectedTopicCounts[phase.id]!);
    });
  }

  test('topic ids are unique across the whole course', () {
    final ids = [
      for (final p in PhasesData.phases)
        for (final t in p.topics) t.id,
    ];
    expect(ids.toSet().length, ids.length);
  });
}
