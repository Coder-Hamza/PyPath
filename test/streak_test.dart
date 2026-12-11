import 'package:flutter_test/flutter_test.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// Records a study day for each date in [days] using [setNow].
  Future<void> studyOn(
    ProgressService s,
    void Function(DateTime) setNow,
    List<DateTime> days,
  ) async {
    for (final d in days) {
      setNow(d);
      await s.recordStudyActivity();
    }
  }

  test('only one freeze per calendar week', () async {
    var now = DateTime(2026, 3, 2, 9); // Monday
    final s = ProgressService(clock: () => now);
    await s.init();

    // Mon, (miss Tue), Wed, (miss Thu), Fri  — same week, two gaps.
    await studyOn(s, (d) => now = d, [
      DateTime(2026, 3, 2, 9),
      DateTime(2026, 3, 4, 9),
      DateTime(2026, 3, 6, 9),
    ]);
    // Only the newest gap (Thu) can be frozen; Tue breaks the chain.
    expect(s.currentStreak, 2);
    expect(s.streakInfo.frozenDays, [DateTime(2026, 3, 5)]);
    expect(s.streakInfo.freezeAvailable, isFalse);
  });

  test('gaps in different weeks can each be frozen', () async {
    var now = DateTime(2026, 3, 5, 9);
    final s = ProgressService(clock: () => now);
    await s.init();

    // Thu 5, (miss Fri 6), Sat 7, Sun 8, Mon 9, (miss Tue 10), Wed 11
    await studyOn(s, (d) => now = d, [
      DateTime(2026, 3, 5),
      DateTime(2026, 3, 7),
      DateTime(2026, 3, 8),
      DateTime(2026, 3, 9),
      DateTime(2026, 3, 11),
    ]);
    expect(s.currentStreak, 5);
    expect(s.streakInfo.frozenDays.length, 2);
  });

  test('badges: Week Warrior at 7 days, Month Master at 30', () async {
    var now = DateTime(2026, 1, 1, 10);
    final s = ProgressService(clock: () => now);
    await s.init();

    await studyOn(s, (d) => now = d, [
      for (var i = 0; i < 6; i++) DateTime(2026, 1, 1 + i, 10),
    ]);
    expect(s.streakBadge, isNull);

    await studyOn(s, (d) => now = d, [DateTime(2026, 1, 7, 10)]);
    expect(s.currentStreak, 7);
    expect(s.streakBadge, 'Week Warrior!');

    await studyOn(s, (d) => now = d, [
      for (var i = 7; i < 30; i++) DateTime(2026, 1, 1 + i, 10),
    ]);
    expect(s.currentStreak, 30);
    expect(s.streakBadge, 'Month Master!');
  });

  test('best streak is saved and survives a broken streak', () async {
    var now = DateTime(2026, 2, 1, 10);
    final s = ProgressService(clock: () => now);
    await s.init();
    await studyOn(s, (d) => now = d, [
      for (var i = 0; i < 4; i++) DateTime(2026, 2, 1 + i, 10),
    ]);

    now = DateTime(2026, 2, 20, 10); // long break
    final reloaded = ProgressService(clock: () => now);
    await reloaded.init();
    expect(reloaded.currentStreak, 0);
    expect(reloaded.bestStreak, 4);
  });

  test('weekly chart reports minutes per day', () async {
    var now = DateTime(2026, 4, 8, 10);
    final s = ProgressService(clock: () => now);
    await s.init();

    await s.recordStudyActivity();
    await s.addStudyTime(const Duration(minutes: 20));
    now = DateTime(2026, 4, 10, 10);
    await s.recordStudyActivity();
    await s.addStudyTime(const Duration(minutes: 12));
    await s.addStudyTime(const Duration(minutes: 3));

    final week = s.lastSevenDays;
    expect(week.length, 7);
    expect(week.last.day, DateTime(2026, 4, 10));
    expect(week.last.minutes, 15);
    expect(week[4].minutes, 20); // Apr 8
    expect(week[5].frozen, isTrue); // Apr 9 covered by the freeze
    expect(s.minutesToday, 15);
  });
}
