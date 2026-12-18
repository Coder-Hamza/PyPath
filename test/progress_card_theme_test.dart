import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pypath/core/constants/app_colors.dart';
import 'package:pypath/core/theme/app_theme.dart';
import 'package:pypath/domain/models/difficulty.dart';
import 'package:pypath/presentation/screens/progress_card_screen.dart';
import 'package:pypath/presentation/widgets/offline_banner.dart';
import 'package:pypath/services/backup_service.dart';
import 'package:pypath/services/connectivity_service.dart';
import 'package:pypath/services/greeting.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:pypath/services/user_prefs_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    AppTheme.applyVariant(AppThemeVariant.dark);
  });

  group('progress card', () {
    test('data comes from progress + settings', () async {
      final progress = ProgressService();
      await progress.init();
      final prefs = UserPrefsService();
      await prefs.init();
      await prefs.completeOnboarding(
        dailyGoalMinutes: 30,
        learningGoal: LearningGoal.freelancing,
        username: '  Ayesha   Khan ',
      );
      await progress.submitQuiz(
        topicId: 'p1_t1',
        correctAnswers: 4,
        totalQuestions: 4,
      );
      await progress.submitQuiz(
        topicId: 'p1_t2',
        correctAnswers: 3,
        totalQuestions: 4,
      );

      final data = ProgressCardData.from(progress, prefs);
      expect(data.name, 'Ayesha Khan');
      expect(data.goal, contains('Freelancing'));
      expect(data.topicsDone, 2);
      expect(data.phaseId, 1);
      expect(data.difficulty, Difficulty.beginner);
      expect(data.bestScores.first.value, 100);
      expect(data.streak, 1);
    });

    testWidgets('card is captured as a PNG image', (tester) async {
      final key = GlobalKey();
      const data = ProgressCardData(
        name: 'Ali',
        phaseId: 3,
        phaseTitle: 'SQL & Databases',
        difficulty: Difficulty.intermediate,
        percent: 42,
        topicsDone: 31,
        totalTopics: 74,
        streak: 9,
        bestStreak: 12,
        bestScores: [MapEntry('Lists', 100), MapEntry('JOINs Explained', 75)],
        goal: 'Get a Job',
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: const ProgressCard(data: data),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('42%'), findsOneWidget);
      expect(find.text('Ali'), findsOneWidget);

      final png = await tester.runAsync(
        () => captureBoundaryPng(key, pixelRatio: 2),
      );
      expect(png, isNotNull);
      // PNG signature: 89 50 4E 47 0D 0A 1A 0A
      expect(png!.sublist(0, 8), [
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
      ]);
      // IHDR width = 340 dp * 2 px.
      final width =
          (png[16] << 24) | (png[17] << 16) | (png[18] << 8) | png[19];
      expect(width, 680);
    });
  });

  group('theme switching', () {
    test('variant changes the palette and persists', () async {
      final prefs = UserPrefsService();
      await prefs.init();
      expect(prefs.themeVariant, AppThemeVariant.dark);
      expect(AppTheme.background, AppPalette.dark.background);

      await prefs.setThemeVariant(AppThemeVariant.amoled);
      expect(AppTheme.background, const Color(0xFF000000));
      // Glass design: screens are transparent over the painted background;
      // the opaque surface (sheets, dialogs) follows the variant.
      expect(AppTheme.darkTheme.scaffoldBackgroundColor, Colors.transparent);
      expect(AppTheme.darkTheme.canvasColor, AppPalette.amoled.surface);

      AppTheme.applyVariant(AppThemeVariant.dark);
      final reloaded = UserPrefsService();
      await reloaded.init(); // loading applies the saved variant
      expect(reloaded.themeVariant, AppThemeVariant.amoled);
      expect(AppTheme.background, AppPalette.amoled.background);

      await reloaded.setThemeVariant(AppThemeVariant.darkBlue);
      expect(AppTheme.card, AppPalette.darkBlue.card);
    });

    testWidgets('MaterialApp rebuilds with the new theme', (tester) async {
      final prefs = UserPrefsService();
      await prefs.init();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: prefs,
          child: Builder(
            builder: (context) {
              final v = context.watch<UserPrefsService>().themeVariant;
              AppTheme.applyVariant(v);
              return MaterialApp(
                theme: AppTheme.darkTheme,
                home: const Scaffold(),
              );
            },
          ),
        ),
      );
      Color bg() =>
          tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!.canvasColor;
      expect(bg(), AppPalette.dark.surface);

      await prefs.setThemeVariant(AppThemeVariant.darkBlue);
      await tester.pumpAndSettle();
      expect(bg(), AppPalette.darkBlue.surface);
    });

    test('text size settings', () async {
      final prefs = UserPrefsService();
      await prefs.init();
      expect(prefs.textSize, LessonTextSize.medium);
      await prefs.setTextSize(LessonTextSize.large);
      final reloaded = UserPrefsService();
      await reloaded.init();
      expect(reloaded.textSize.scale, greaterThan(1));
      expect(reloaded.timerEnabled, isTrue);
      await reloaded.setChallengeMode(true);
      await reloaded.setTimerEnabled(false);
      expect(reloaded.quizTimerOn, isTrue); // challenge forces the timer
    });
  });

  group('greeting, difficulty, filter', () {
    test('greeting by time of day and streak message', () {
      expect(
        Greeting.greet(DateTime(2026, 1, 1, 8), 'Sara'),
        'Good morning, Sara!',
      );
      expect(Greeting.partOfDay(DateTime(2026, 1, 1, 13)), 'Good afternoon');
      expect(Greeting.partOfDay(DateTime(2026, 1, 1, 20)), 'Good evening');
      expect(Greeting.partOfDay(DateTime(2026, 1, 1, 2)), 'Good evening');
      expect(Greeting.streakMessage(0), 'Start your journey today!');
      expect(Greeting.streakMessage(3), 'Keep it up!');
      expect(Greeting.streakMessage(7), "You're on fire!");
      expect(Greeting.streakMessage(30), 'Unstoppable!');
      expect(Greeting.todayLine(15, 30), 'Today: 15/30 min studied');
    });

    test('difficulty per phase and filter persistence', () async {
      expect(Difficulty.forPhase(2), Difficulty.beginner);
      expect(Difficulty.forPhase(3), Difficulty.intermediate);
      expect(Difficulty.forPhase(5), Difficulty.intermediate);
      expect(Difficulty.forTopicId('p6_t1'), Difficulty.advanced);
      expect(Difficulty.forTopicId('p10_t10'), Difficulty.advanced);

      final prefs = UserPrefsService();
      await prefs.init();
      await prefs.setDifficultyFilter(Difficulty.intermediate);
      final reloaded = UserPrefsService();
      await reloaded.init();
      expect(reloaded.difficultyFilter, Difficulty.intermediate);
      await reloaded.setDifficultyFilter(null);
      expect(reloaded.difficultyFilter, isNull);
    });
  });

  group('offline & backup', () {
    testWidgets('offline banner follows connectivity', (tester) async {
      final events = StreamController<bool>();
      final connectivity = ConnectivityService(
        changes: events.stream,
        check: () async => true,
      );
      await connectivity.init();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: connectivity,
          child: MaterialApp(
            theme: ThemeData.dark(),
            builder: (context, child) => OfflineBanner(child: child!),
            home: const Scaffold(body: Text('lesson')),
          ),
        ),
      );
      expect(find.textContaining('Offline Mode'), findsNothing);

      events.add(false);
      await tester.pumpAndSettle();
      expect(find.textContaining('Offline Mode'), findsOneWidget);
      expect(find.text('lesson'), findsOneWidget);

      events.add(true);
      await tester.pumpAndSettle();
      expect(find.textContaining('Offline Mode'), findsNothing);
      await events.close();
    });

    test('backup file round-trip restores progress (chat excluded)', () async {
      final dir = await Directory.systemTemp.createTemp('pypath_backup_test');
      addTearDown(() => dir.delete(recursive: true));
      SharedPreferences.setMockInitialValues({'pypath_chat_history': '[]'});

      final progress = ProgressService();
      await progress.init();
      await progress.submitQuiz(
        topicId: 'p1_t1',
        correctAnswers: 4,
        totalQuestions: 4,
      );
      await progress.toggleBookmark('p1_t3');

      final backup = BackupService(directory: () async => dir);
      final file = await backup.writeBackup();
      expect(file, isNotNull);
      final json = await file!.readAsString();
      expect(json, contains('pypath_completed_topics'));
      expect(json, isNot(contains('pypath_chat_history')));

      await progress.resetProgress();
      expect(progress.isTopicCompleted('p1_t1'), isFalse);

      expect(await backup.restore(), isTrue);
      await progress.reload();
      expect(progress.isTopicCompleted('p1_t1'), isTrue);
      expect(progress.isBookmarked('p1_t3'), isTrue);
    });

    test('text progress report', () async {
      final progress = ProgressService();
      await progress.init();
      final prefs = UserPrefsService();
      await prefs.init();
      await prefs.setUsername('Bilal');
      await progress.submitQuiz(
        topicId: 'p1_t1',
        correctAnswers: 4,
        totalQuestions: 4,
      );
      final report = BackupService.progressReport(
        progress,
        prefs,
        now: DateTime(2026, 12, 11),
      );
      expect(report, contains('Bilal • 11/12/2026'));
      expect(report, contains('1/74 topics'));
      expect(report, contains('🟢 Beginner'));
      expect(report, contains('Best quiz scores:'));
    });
  });
}
