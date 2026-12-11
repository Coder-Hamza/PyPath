import 'package:flutter_test/flutter_test.dart';
import 'package:pypath/data/content/phases_data.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('unlock & progress', () {
    test('only phase 1 is unlocked initially', () async {
      final service = ProgressService();
      await service.init();
      expect(service.isPhaseUnlocked(1), isTrue);
      expect(service.isPhaseUnlocked(2), isFalse);
      expect(service.overallProgressPercent, 0);
    });

    test('passing every phase 1 quiz unlocks phase 2 and persists', () async {
      final service = ProgressService();
      await service.init();

      QuizSubmissionResult? last;
      for (final topic in PhasesData.phases.first.topics) {
        last = await service.submitQuiz(
          topicId: topic.id,
          correctAnswers: topic.quiz.length,
          totalQuestions: topic.quiz.length,
        );
      }

      expect(last!.phaseNewlyCompleted, isTrue);
      expect(last.unlockedPhaseId, 2);
      expect(service.isPhaseCompleted(1), isTrue);
      expect(service.overallProgress, greaterThan(0));

      final reloaded = ProgressService();
      await reloaded.init();
      expect(reloaded.isPhaseUnlocked(2), isTrue);
      expect(reloaded.isPhaseUnlocked(3), isFalse);
      expect(reloaded.quizScore('p1_t1'), 100);
    });

    test(
      'a failing score saves the score but does not complete the topic',
      () async {
        final service = ProgressService();
        await service.init();
        final result = await service.submitQuiz(
          topicId: 'p1_t1',
          correctAnswers: 1,
          totalQuestions: 4,
        );
        expect(result.passed, isFalse);
        expect(result.scorePercent, 25);
        expect(service.isTopicCompleted('p1_t1'), isFalse);
        expect(service.quizScore('p1_t1'), 25);
      },
    );

    test('2 of 4 correct (50%) passes', () async {
      final service = ProgressService();
      await service.init();
      final result = await service.submitQuiz(
        topicId: 'p1_t2',
        correctAnswers: 2,
        totalQuestions: 4,
      );
      expect(result.passed, isTrue);
      expect(service.isTopicCompleted('p1_t2'), isTrue);
    });

    test('saved unlocks are never re-locked when content changes', () async {
      SharedPreferences.setMockInitialValues({
        'pypath_unlocked_phases': ['1', '2', '3'],
      });
      final service = ProgressService();
      await service.init();
      expect(service.isPhaseUnlocked(3), isTrue);
    });
  });

  group('bookmarks', () {
    test('toggle, list and persist bookmarks', () async {
      final service = ProgressService();
      await service.init();

      expect(await service.toggleBookmark('p1_t3'), isTrue);
      expect(await service.toggleBookmark('p2_t1'), isTrue);
      expect(service.bookmarkCount, 2);
      // Most recent first.
      expect(service.bookmarkedTopics.first.topic.id, 'p2_t1');
      expect(service.bookmarkedTopics.first.phase.id, 2);

      expect(await service.toggleBookmark('p1_t3'), isFalse);
      expect(service.isBookmarked('p1_t3'), isFalse);

      final reloaded = ProgressService();
      await reloaded.init();
      expect(reloaded.isBookmarked('p2_t1'), isTrue);
      expect(reloaded.bookmarkCount, 1);
    });

    test('reset keeps bookmarks but clears progress', () async {
      final service = ProgressService();
      await service.init();
      await service.toggleBookmark('p1_t1');
      await service.submitQuiz(
        topicId: 'p1_t1',
        correctAnswers: 4,
        totalQuestions: 4,
      );
      await service.resetProgress();
      expect(service.isBookmarked('p1_t1'), isTrue);
      expect(service.completedTopicsCount, 0);
      expect(service.currentStreak, 0);
    });
  });

  group('dashboard', () {
    test(
      'streak counts consecutive days and survives a missed today',
      () async {
        var now = DateTime(2026, 3, 10, 9);
        final service = ProgressService(clock: () => now);
        await service.init();

        await service.recordStudyActivity(); // Mar 10
        now = DateTime(2026, 3, 11, 21);
        await service.recordStudyActivity(); // Mar 11
        now = DateTime(2026, 3, 12, 8);
        await service.recordStudyActivity(); // Mar 12
        expect(service.currentStreak, 3);
        expect(service.studiedToday, isTrue);

        // Next morning, before studying: streak still shows 3.
        now = DateTime(2026, 3, 13, 7);
        expect(service.currentStreak, 3);
        expect(service.studiedToday, isFalse);

        // Missed one whole day (Mar 13): the weekly streak freeze covers it.
        now = DateTime(2026, 3, 14, 7);
        expect(service.currentStreak, 3);

        // Missed two days in a row: streak resets (best record kept).
        now = DateTime(2026, 3, 15, 7);
        expect(service.currentStreak, 0);
        expect(service.longestStreak, 3);
        expect(service.bestStreak, 3);
      },
    );

    test('study time accumulates and is capped per session', () async {
      final service = ProgressService();
      await service.init();
      await service.addStudyTime(const Duration(minutes: 10));
      await service.addStudyTime(const Duration(hours: 5)); // capped to 45m
      expect(service.timeSpent, const Duration(minutes: 55));
      expect(service.timeSpentLabel, '55m');

      final reloaded = ProgressService();
      await reloaded.init();
      expect(reloaded.timeSpent, const Duration(minutes: 55));
    });

    test('next milestone points at the first unfinished phase', () async {
      final service = ProgressService();
      await service.init();
      expect(service.nextMilestone.title, contains('Phase 1'));
      expect(service.nextMilestone.progress, 0);

      for (final t in PhasesData.phases.first.topics) {
        await service.markTopicCompleted(t.id);
      }
      expect(service.nextMilestone.title, contains('Phase 2'));
    });
  });

  group('search', () {
    test('finds topics by name, case-insensitive', () async {
      final service = ProgressService();
      await service.init();

      final loops = service.searchTopics('LOOPS');
      expect(loops, isNotEmpty);
      expect(loops.first.topic.title.toLowerCase(), contains('loops'));

      expect(service.searchTopics('   '), isEmpty);
      expect(service.searchTopics('zzzz-no-such-topic'), isEmpty);
    });

    test('matches by phase title too and reports lock state', () async {
      final service = ProgressService();
      await service.init();
      final hits = service.searchTopics('docker');
      expect(hits, isNotEmpty);
      expect(hits.first.phase.id, 9);
      expect(hits.first.phase.isLocked, isTrue);
    });
  });
}
