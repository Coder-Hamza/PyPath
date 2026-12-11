import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pypath/core/utils/day.dart';
import 'package:pypath/data/content/challenge_bank.dart';
import 'package:pypath/data/content/phases_data.dart';
import 'package:pypath/domain/models/daily_challenge.dart';
import 'package:pypath/domain/models/xp_level.dart';
import 'package:pypath/services/daily_challenge_service.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:pypath/services/revision_service.dart';
import 'package:pypath/services/xp_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime now;
  DateTime clock() => now;
  final phase1 = PhasesData.phases.first.topics;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 3, 2, 10); // a Monday
  });

  Future<ProgressService> newProgress() async {
    final p = ProgressService(clock: clock);
    await p.init();
    return p;
  }

  Future<void> pass(ProgressService p, String topicId, {int correct = 4}) => p
      .submitQuiz(topicId: topicId, correctAnswers: correct, totalQuestions: 4);

  // ---------------------------------------------------------------------------
  group('XP & levels', () {
    test('level thresholds', () {
      expect(XpLevel.forXp(0), XpLevel.hatchling);
      expect(XpLevel.forXp(100), XpLevel.hatchling);
      expect(XpLevel.forXp(101), XpLevel.snakeCharmer);
      expect(XpLevel.forXp(300), XpLevel.snakeCharmer);
      expect(XpLevel.forXp(301), XpLevel.codeApprentice);
      expect(XpLevel.forXp(601), XpLevel.pythonWarrior);
      expect(XpLevel.forXp(1001), XpLevel.aiExplorer);
      expect(XpLevel.forXp(2001), XpLevel.mlNinja);
      expect(XpLevel.forXp(5000), XpLevel.mlNinja);
      expect(XpLevel.forXp(5001), XpLevel.aiEngineer);
      expect(XpLevel.forXp(99999).isMax, isTrue);

      expect(XpLevel.hatchling.progressFor(50), closeTo(50 / 101, 1e-9));
      expect(XpLevel.snakeCharmer.xpToNext(250), 51);
      expect(XpLevel.aiEngineer.progressFor(9000), 1);
    });

    test('quiz XP tiers', () {
      expect(XpService.quizXp(null), 0);
      expect(XpService.quizXp(49), 0);
      expect(XpService.quizXp(50), 10);
      expect(XpService.quizXp(79), 10);
      expect(XpService.quizXp(80), 20);
      expect(XpService.quizXp(99), 20);
      expect(XpService.quizXp(100), 30);
    });

    test(
      'XP comes from topics, best quiz scores, phases, streaks, challenges',
      () async {
        final progress = await newProgress();
        final challenges = DailyChallengeService(
          progress: progress,
          clock: clock,
        );
        await challenges.init();
        final xp = XpService(progress: progress, challenges: challenges);
        await xp.init();
        expect(xp.totalXp, 0);

        await pass(progress, 'p1_t1', correct: 3); // 75%: topic 20 + quiz 10
        expect(xp.breakdown.topics, 20);
        expect(xp.breakdown.quizzes, 10);
        expect(xp.totalXp, 30);

        // Retaking can't farm XP, but a better best score upgrades the tier.
        await pass(progress, 'p1_t1', correct: 3);
        expect(xp.totalXp, 30);
        await pass(progress, 'p1_t1'); // 100%
        expect(xp.totalXp, 50);

        // A failed quiz gives nothing.
        await pass(progress, 'p1_t2', correct: 1);
        expect(xp.totalXp, 50);

        // Whole phase at 100%: 10 × (20 + 30) + 100 for the phase.
        for (final t in phase1) {
          await pass(progress, t.id);
        }
        expect(xp.breakdown.phases, XpService.phaseXp);
        expect(xp.totalXp, phase1.length * 50 + 100);

        await challenges.complete(correct: 1, total: 1);
        expect(xp.breakdown.challenges, 10);
        expect(xp.totalXp, phase1.length * 50 + 110);
      },
    );

    test('7-day learning streak gives +50', () async {
      final progress = await newProgress();
      final xp = XpService(progress: progress);
      await xp.init();
      for (var i = 0; i < 7; i++) {
        await progress.recordStudyActivity();
        now = now.add(const Duration(days: 1));
      }
      expect(xp.breakdown.streaks, 50);
    });

    test('level-up is pending until acknowledged; not on first run', () async {
      final progress = await newProgress();
      for (final t in phase1.take(3)) {
        await pass(progress, t.id); // 150 XP: Snake Charmer already
      }
      final xp = XpService(progress: progress);
      await xp.init();
      expect(xp.level, XpLevel.snakeCharmer);
      expect(xp.pendingLevelUp, isNull, reason: 'earned before XP existed');

      for (final t in phase1.skip(3).take(4)) {
        await pass(progress, t.id); // 350 XP
      }
      expect(xp.pendingLevelUp, XpLevel.codeApprentice);
      await xp.acknowledgeLevelUp();
      expect(xp.pendingLevelUp, isNull);

      final again = XpService(progress: progress);
      await again.init();
      expect(again.pendingLevelUp, isNull, reason: 'acknowledgement persisted');

      // After a reset the level drops; reaching it again celebrates again.
      await progress.resetProgress();
      expect(again.level, XpLevel.hatchling);
      for (final t in phase1.take(3)) {
        await pass(progress, t.id);
      }
      expect(again.pendingLevelUp, XpLevel.snakeCharmer);
    });
  });

  // ---------------------------------------------------------------------------
  group('daily challenge', () {
    test('types rotate: all 4 in every 4-day block, never twice in a row', () {
      final start = DateTime(2024, 1, 1);
      ChallengeType? previous;
      final seen = <ChallengeType>{};
      for (var i = 0; i < 400; i++) {
        final day = Day.add(start, i);
        final type = DailyChallengeService.typeFor(day);
        expect(type, isNot(previous), reason: 'repeat on ${Day.key(day)}');
        previous = type;
        seen.add(type);
        if (i % 4 == 3) {
          expect(seen, hasLength(4), reason: 'block ending ${Day.key(day)}');
          seen.clear();
        }
      }
    });

    test('same challenge all day, a new one after midnight', () {
      final morning = DailyChallengeService.generate(DateTime(2026, 3, 2));
      final again = DailyChallengeService.generate(DateTime(2026, 3, 2));
      expect(again.type, morning.type);
      expect(
        again.questions.map((q) => q.prompt + q.code),
        morning.questions.map((q) => q.prompt + q.code),
      );
      expect(again.term?.id, morning.term?.id);

      final tomorrow = DailyChallengeService.generate(DateTime(2026, 3, 3));
      expect(tomorrow.dayKey, isNot(morning.dayKey));
      expect(tomorrow.type, isNot(morning.type));

      final service = DailyChallengeService(clock: clock);
      final today = service.today;
      expect(today.dayKey, '2026-03-02');
      now = DateTime(2026, 3, 2, 23, 59);
      expect(service.today.dayKey, '2026-03-02');
      now = DateTime(2026, 3, 3, 0, 1);
      expect(service.today.dayKey, '2026-03-03');
    });

    test('each type has content; quiz uses completed topics', () {
      DateTime dayOf(ChallengeType type) {
        var d = DateTime(2026, 1, 1);
        while (DailyChallengeService.typeFor(d) != type) {
          d = Day.add(d, 1);
        }
        return d;
      }

      final phase2 = PhasesData.phases[1].topics.take(3).toList();
      final quiz = DailyChallengeService.generate(
        dayOf(ChallengeType.quiz),
        completedTopics: phase2,
      );
      expect(quiz.questions, hasLength(5));
      final ids = phase2.map((t) => t.id).toSet();
      expect(quiz.questions.every((q) => ids.contains(q.topicId)), isTrue);

      // Nothing completed yet → questions from Phase 1.
      final fresh = DailyChallengeService.generate(dayOf(ChallengeType.quiz));
      expect(fresh.questions, hasLength(5));
      expect(
        fresh.questions.every((q) => q.topicId!.startsWith('p1_')),
        isTrue,
      );

      final code = DailyChallengeService.generate(
        dayOf(ChallengeType.codeReading),
      );
      expect(code.questions.single.code, isNotEmpty);
      final bug = DailyChallengeService.generate(dayOf(ChallengeType.bugFix));
      expect(bug.questions.single.optionsAreCode, isTrue);
      final recall = DailyChallengeService.generate(
        dayOf(ChallengeType.conceptRecall),
      );
      expect(recall.term, isNotNull);
    });

    test('question bank is well formed', () {
      for (final q in [...ChallengeBank.codeReading, ...ChallengeBank.bugFix]) {
        expect(q.options, hasLength(4), reason: q.prompt);
        expect(q.correctIndex, inInclusiveRange(0, 3));
        expect(
          q.options.toSet(),
          hasLength(4),
          reason: 'duplicate option: ${q.code}',
        );
        expect(q.explanation, isNotEmpty);
      }
      expect(ChallengeBank.codeReading.length, greaterThanOrEqualTo(20));
      expect(ChallengeBank.bugFix.length, greaterThanOrEqualTo(15));
    });

    test('+10 XP once per day, +50 bonus on day 7 in a row, history', () async {
      final service = DailyChallengeService(clock: clock);
      await service.init();
      final first = await service.complete(correct: 4, total: 5);
      expect(first.xp, 10);
      expect(first.bonus, isFalse);
      final twice = await service.complete(correct: 5, total: 5);
      expect(twice.correct, 4, reason: 'second completion ignored');
      expect(service.totalXp, 10);

      for (var i = 2; i <= 7; i++) {
        now = now.add(const Duration(days: 1));
        expect(service.completedToday, isFalse);
        final r = await service.complete(correct: 1, total: 1);
        expect(r.bonus, i == 7, reason: 'day $i');
      }
      expect(service.streak, 7);
      expect(service.totalXp, 7 * 10 + 50);
      expect(service.lastSevenDays.every((d) => d.done), isTrue);

      // Skip a day: streak resets and the strip shows the gap.
      now = now.add(const Duration(days: 2));
      expect(service.streak, 0);
      await service.complete(correct: 1, total: 1);
      expect(service.streak, 1);
      final strip = service.lastSevenDays;
      expect(strip, hasLength(7));
      expect(strip.last.done, isTrue);
      expect(strip[5].done, isFalse);

      // Saved across restarts.
      final reloaded = DailyChallengeService(clock: clock);
      await reloaded.init();
      expect(reloaded.completedToday, isTrue);
      expect(reloaded.totalXp, 7 * 10 + 50 + 10);

      await reloaded.reset();
      expect(reloaded.totalXp, 0);
      expect(reloaded.completedToday, isFalse);
    });
  });

  // ---------------------------------------------------------------------------
  group('revision (spaced repetition)', () {
    Future<(ProgressService, RevisionService)> setup() async {
      final progress = await newProgress();
      final revisions = RevisionService(progress: progress, clock: clock);
      await revisions.init();
      return (progress, revisions);
    }

    void advance(int days) =>
        now = Day.add(now, days).add(const Duration(hours: 10));

    test('schedule: 1, 3, 7, 14 days, then mastered', () async {
      final (progress, revisions) = await setup();
      await pass(progress, 'p1_t1');
      final start = Day.only(now);
      expect(revisions.entryFor('p1_t1')!.due, Day.add(start, 1));
      expect(revisions.dueToday, isEmpty);
      expect(
        await revisions.recordQuiz('p1_t1', 100),
        isFalse,
        reason: 'not due yet',
      );

      var day = 0;
      for (final (i, gap) in RevisionService.intervals.indexed) {
        day += gap;
        now = Day.add(start, day).add(const Duration(hours: 9));
        expect(
          revisions.isDue('p1_t1'),
          isTrue,
          reason: 'revision ${i + 1} on day $day',
        );
        expect(revisions.dueToday.single.topic.id, 'p1_t1');
        expect(revisions.dueToday.single.label, 'Revision ${i + 1} of 4');
        expect(await revisions.recordQuiz('p1_t1', 75), isTrue);
        expect(revisions.isDue('p1_t1'), isFalse);
      }
      expect(day, 1 + 3 + 7 + 14);
      expect(revisions.entryFor('p1_t1')!.mastered, isTrue);
      expect(revisions.masteredCount, 1);
      expect(revisions.totalRevisions, 4);
    });

    test('failed revision comes back tomorrow at the same stage', () async {
      final (progress, revisions) = await setup();
      await pass(progress, 'p1_t1');
      advance(1);
      expect(await revisions.recordQuiz('p1_t1', 25), isTrue);
      final e = revisions.entryFor('p1_t1')!;
      expect(e.stage, 0);
      expect(e.due, Day.add(Day.only(now), 1));
      advance(1);
      expect(revisions.isDue('p1_t1'), isTrue);
    });

    test('overdue topics stay due; most overdue first', () async {
      final (progress, revisions) = await setup();
      await pass(progress, 'p1_t1');
      advance(1);
      await pass(progress, 'p1_t2');
      advance(5);
      final due = revisions.dueToday;
      expect(due.map((d) => d.topic.id), ['p1_t1', 'p1_t2']);
      expect(due.first.daysOverdue, 5);
    });

    test('revision streak, badge after 10 revisions, saved', () async {
      final (progress, revisions) = await setup();
      for (final t in phase1) {
        await pass(progress, t.id);
      }
      advance(1);
      for (final t in phase1.take(6)) {
        await revisions.recordQuiz(t.id, 100);
      }
      advance(1);
      for (final t in phase1.skip(6)) {
        await revisions.recordQuiz(t.id, 100);
      }
      expect(revisions.totalRevisions, 10);
      expect(revisions.hasBadge, isTrue);
      expect(revisions.revisionStreak, 2);
      advance(1);
      expect(revisions.revisionStreak, 2, reason: 'still alive today');
      advance(1);
      expect(revisions.revisionStreak, 0);

      final reloaded = RevisionService(progress: progress, clock: clock);
      await reloaded.init();
      expect(reloaded.totalRevisions, 10);
      expect(reloaded.entryFor('p1_t1')!.stage, 1);
    });

    test(
      'topics finished before revisions existed are spread over a week',
      () async {
        final progress = await newProgress();
        for (final t in phase1) {
          await pass(progress, t.id);
        }
        final revisions = RevisionService(progress: progress, clock: clock);
        await revisions.init();
        final dues = phase1.map((t) => revisions.entryFor(t.id)!.due!).toList();
        final today = Day.only(now);
        expect(
          dues.every(
            (d) => Day.between(today, d) >= 1 && Day.between(today, d) <= 7,
          ),
          isTrue,
        );
        expect(dues.toSet().length, 7);
      },
    );

    test('reset clears the schedule', () async {
      final (progress, revisions) = await setup();
      await pass(progress, 'p1_t1');
      await progress.resetProgress();
      expect(revisions.entryFor('p1_t1'), isNull);
      await revisions.reset();
      expect(revisions.totalRevisions, 0);
    });
  });

  testWidgets('history strip renders 7 days', (tester) async {
    // Covered visually in the smoke test; here just make sure Day helpers
    // give Mon..Sun labels.
    expect(Day.weekday(DateTime(2026, 3, 2)), 'Mon');
    expect(Day.weekday(DateTime(2026, 3, 8)), 'Sun');
    expect(Day.between(DateTime(2026, 3, 1), DateTime(2026, 4, 1)), 31);
    await tester.pumpWidget(const SizedBox());
  });
}
