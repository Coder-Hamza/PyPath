import 'package:flutter_test/flutter_test.dart';

import 'package:pypath/core/utils/extensions.dart';

void main() {
  test('DateTime extensions match the Day helpers', () {
    final d = DateTime(2026, 3, 9, 18, 30);
    expect(d.dateOnly, DateTime(2026, 3, 9));
    expect(d.dayKey, '2026-03-09');
    expect(d.addDays(23), DateTime(2026, 4, 1));
    expect(d.daysUntil(DateTime(2026, 3, 12)), 3);
    expect(d.daySeed, 20260309);
    expect(d.weekdayShort, 'Mon');
    expect(d.isSameDay(DateTime(2026, 3, 9, 1)), isTrue);
    expect(d.isSameDay(DateTime(2026, 3, 10)), isFalse);
  });

  test('String extensions', () {
    expect('  '.isBlank, isTrue);
    expect(' x '.isBlank, isFalse);
    expect('python'.capitalized, 'Python');
    expect(''.capitalized, '');
    expect('Hello world'.ellipsize(5), 'Hell…');
    expect('Hi'.ellipsize(5), 'Hi');
    expect('2026-12-12'.toDay(), DateTime(2026, 12, 12));
    expect('nope'.toDay(), isNull);
  });
}
