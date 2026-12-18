import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pypath/data/content/phases_data.dart';
import 'package:pypath/data/content/tips_data.dart';
import 'package:pypath/presentation/screens/about_screen.dart';
import 'package:pypath/presentation/screens/home_screen.dart';
import 'package:pypath/presentation/screens/quiz_screen.dart';
import 'package:pypath/presentation/screens/topic_screen.dart';
import 'package:pypath/presentation/widgets/motion.dart';
import 'package:pypath/presentation/widgets/phase_card.dart';
import 'package:pypath/services/certificate_service.dart';
import 'package:pypath/services/daily_challenge_service.dart';
import 'package:pypath/services/notes_service.dart';
import 'package:pypath/services/notification_service.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:pypath/services/report_service.dart';
import 'package:pypath/services/revision_service.dart';
import 'package:pypath/services/snippet_service.dart';
import 'package:pypath/services/user_prefs_service.dart';
import 'package:pypath/services/xp_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProgressService progress;
  late UserPrefsService prefs;
  late NotesService notes;
  late ReportService reports;
  final phase1 = PhasesData.phases.first.topics;

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    progress = ProgressService();
    await progress.init();
    prefs = UserPrefsService();
    await prefs.init();
    notes = NotesService();
    await notes.init();
    reports = ReportService();
    await reports.init();
  });

  Future<void> pumpApp(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2280); // 360 x 760 dp
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: progress),
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider.value(value: notes),
          ChangeNotifierProvider.value(value: reports),
          ChangeNotifierProvider(create: (_) => NotificationService()),
          ChangeNotifierProvider(
            create: (_) => DailyChallengeService(progress: progress),
          ),
          ChangeNotifierProvider(create: (_) => XpService(progress: progress)),
          ChangeNotifierProvider(
            create: (_) => RevisionService(progress: progress),
          ),
          ChangeNotifierProvider(
            create: (_) => CertificateService(progress: progress, prefs: prefs),
          ),
          ChangeNotifierProvider(create: (_) => SnippetService()),
        ],
        child: MaterialApp(theme: ThemeData.dark(), home: screen),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tearDownApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  // ---------------------------------------------------------------------------
  group('settings & data', () {
    test('python level and haptics persist', () async {
      expect(prefs.pythonLevel, isNull);
      expect(prefs.hapticsEnabled, isTrue);
      await prefs.completeOnboarding(
        dailyGoalMinutes: 30,
        learningGoal: LearningGoal.getAJob,
        pythonLevel: PythonLevel.intermediate,
      );
      await prefs.setHapticsEnabled(false);
      final reloaded = UserPrefsService();
      await reloaded.init();
      expect(reloaded.pythonLevel, PythonLevel.intermediate);
      expect(reloaded.hapticsEnabled, isFalse);
      await reloaded.setPythonLevel(PythonLevel.advanced);
      expect(reloaded.pythonLevel!.welcome, contains('pro'));
      for (final l in PythonLevel.values) {
        expect(l.welcome, isNotEmpty);
      }
    });

    test('continue topic and "difficult" review list', () async {
      expect(progress.lastTopic, isNull);
      expect(progress.continueTopic.id, 'p1_t1');
      await progress.setLastTopic('p1_t3');
      expect(progress.continueTopic.id, 'p1_t3');
      await progress.markTopicCompleted('p1_t3');
      expect(
        progress.continueTopic.id,
        'p1_t1',
        reason: 'finished → next unfinished',
      );

      expect(await progress.toggleDifficult('p1_t2'), isTrue);
      expect(await progress.toggleDifficult('p1_t5'), isTrue);
      expect(progress.difficultTopics.map((t) => t.topic.id), [
        'p1_t5',
        'p1_t2',
      ]);
      final reloaded = ProgressService();
      await reloaded.init();
      expect(reloaded.isDifficult('p1_t2'), isTrue);
      expect(reloaded.lastTopic!.id, 'p1_t3');
      expect(await reloaded.toggleDifficult('p1_t2'), isFalse);
      expect(reloaded.difficultCount, 1);
    });

    test('problem reports: add, list, export, remove, clear', () async {
      final a = await reports.add(
        topicId: 'p1_t1',
        question: 'What is a variable?',
        reason: ReportReason.wrongAnswer,
        note: '  option B is also right  ',
      );
      await reports.add(
        topicId: 'p1_t2',
        question: 'Q2',
        reason: ReportReason.typo,
      );
      expect(reports.count, 2);
      expect(reports.reports.first.question, 'Q2', reason: 'newest first');
      expect(a.note, 'option B is also right');
      expect(reports.isReported('p1_t1', 'What is a variable?'), isTrue);
      expect(
        reports.exportText(),
        contains('The marked answer is wrong — option B is also right'),
      );

      final reloaded = ReportService();
      await reloaded.init();
      expect(reloaded.count, 2);
      await reloaded.remove(a.id);
      expect(reloaded.count, 1);
      await reloaded.clear();
      expect(reloaded.count, 0);
    });

    test('tip of the day: every phase has tips; rotates daily', () {
      for (final p in PhasesData.phases) {
        expect(TipsData.byPhase[p.id], isNotEmpty, reason: 'phase ${p.id}');
      }
      final today = TipsData.tipFor(3, DateTime(2026, 5, 1));
      expect(TipsData.tipFor(3, DateTime(2026, 5, 1, 23)), today);
      expect(TipsData.tipFor(3, DateTime(2026, 5, 2)), isNot(today));
      expect(TipsData.byPhase[3], contains(today));
    });

    test('read time, related topics', () {
      expect(estimateReadMinutes(['word ' * 199]), 1);
      expect(estimateReadMinutes(['word ' * 401]), 3);
      for (final t in phase1) {
        expect(TopicScreen.readMinutes(t), inInclusiveRange(1, 30));
      }
      final related = TopicScreen.relatedTopics(phase1, 'p1_t5');
      expect(related.length, 3);
      expect(
        related.map((t) => t.id),
        isNot(contains('p1_t4')),
        reason: 'previous has a button',
      );
      expect(
        related.map((t) => t.id),
        isNot(contains('p1_t6')),
        reason: 'next has a button',
      );
      expect(related.map((t) => t.id), isNot(contains('p1_t5')));
      expect(
        TopicScreen.relatedTopics(phase1.take(2).toList(), 'p1_t1').single.id,
        'p1_t2',
      );
    });
  });

  // ---------------------------------------------------------------------------
  group('topic screen', () {
    testWidgets(
      'read time, progress bar, difficult flag, related, prev/next, swipe',
      (tester) async {
        await pumpApp(tester, const TopicScreen(topicId: 'p1_t2'));
        expect(find.byKey(const ValueKey('reading-progress')), findsOneWidget);
        expect(find.textContaining('min read'), findsOneWidget);
        expect(progress.lastTopic?.id, 'p1_t2');

        await tester.tap(find.byTooltip('Mark as difficult'));
        await tester.pump();
        expect(progress.isDifficult('p1_t2'), isTrue);
        expect(find.byTooltip('Remove from review list'), findsOneWidget);
        await tester.pump(const Duration(seconds: 3));

        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('topic-next')),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Related topics'), findsOneWidget);
        expect(find.byKey(const ValueKey('topic-prev')), findsOneWidget);
        await tester.pump();
        // Reading progress moved as we scrolled.
        final bar = tester.widget<LinearProgressIndicator>(
          find.byKey(const ValueKey('reading-progress')),
        );
        expect(bar.value, greaterThan(0));
        expect(tester.takeException(), isNull);
        await tearDownApp(tester);
      },
    );

    testWidgets('next button and swipe change topic', (tester) async {
      await pumpApp(tester, const TopicScreen(topicId: 'p1_t2'));
      // Swipe left → next topic (p1_t3).
      await tester.fling(
        find.text(phase1[1].title).first,
        const Offset(-400, 0),
        1500,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(phase1[2].title), findsWidgets);
      expect(progress.lastTopic?.id, 'p1_t3');

      // Swipe right → back to p1_t2.
      await tester.fling(
        find.text(phase1[2].title).first,
        const Offset(400, 0),
        1500,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(progress.lastTopic?.id, 'p1_t2');
      await tearDownApp(tester);
    });

    testWidgets('unknown topic shows a friendly error page', (tester) async {
      await pumpApp(tester, const TopicScreen(topicId: 'nope'));
      expect(find.text('Lesson not found'), findsOneWidget);
      expect(find.text('Go back'), findsOneWidget);
      await tearDownApp(tester);
    });
  });

  // ---------------------------------------------------------------------------
  group('quiz screen', () {
    testWidgets(
      'report a problem, summary with time / comparison / XP / share',
      (tester) async {
        await prefs.setHapticsEnabled(false);
        final topic = phase1.first;
        // A previous attempt to compare with.
        await progress.submitQuiz(
          topicId: topic.id,
          correctAnswers: 1,
          totalQuestions: 4,
        );

        await pumpApp(
          tester,
          QuizScreen(
            topicId: topic.id,
            timerEnabled: false,
            challengeMode: false,
          ),
        );

        // Report the first question.
        await tester.tap(find.byKey(const ValueKey('report-problem')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Typo or formatting problem'));
        await tester.enterText(
          find.byKey(const ValueKey('report-note')),
          'missing bracket',
        );
        await tester.tap(find.byKey(const ValueKey('report-send')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(reports.count, 1);
        expect(reports.reports.single.reason, ReportReason.typo);
        expect(reports.reports.single.question, topic.quiz.first.question);
        await tester.pump(const Duration(seconds: 5));

        Future<void> tapText(String text) async {
          final f = find.text(text).last;
          await tester.ensureVisible(f);
          await tester.pump();
          await tester.tap(f);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 700));
        }

        for (var i = 0; i < topic.quiz.length; i++) {
          final q = topic.quiz[i];
          await tapText(q.options[q.correctAnswerIndex]);
          await tapText(
            i == topic.quiz.length - 1 ? 'See Results' : 'Next Question',
          );
        }
        await tester.pump(const Duration(seconds: 2));

        expect(find.byKey(const ValueKey('quiz-time')), findsOneWidget);
        expect(find.textContaining('+75% vs last (25%)'), findsOneWidget);
        expect(find.byKey(const ValueKey('quiz-xp-gained')), findsOneWidget);
        expect(
          find.text('+50 XP'),
          findsOneWidget,
          reason: 'topic 20 + quiz 30, after count-up',
        );
        expect(find.byKey(const ValueKey('quiz-share')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tearDownApp(tester);
      },
    );
  });

  // ---------------------------------------------------------------------------
  group('smart home', () {
    testWidgets('beginner: Start Here, challenge banner, continue card, tip', (
      tester,
    ) async {
      await prefs.setPythonLevel(PythonLevel.beginner);
      await pumpApp(tester, const HomeScreen());
      expect(find.byKey(const ValueKey('challenge-banner')), findsOneWidget);
      expect(find.text('Start Here →'), findsOneWidget);
      expect(find.byKey(const ValueKey('continue-learning')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('tip-of-the-day')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('tip-of-the-day')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tearDownApp(tester);
    });

    testWidgets(
      'studied today & not a beginner: no Start Here / continue card',
      (tester) async {
        await prefs.setPythonLevel(PythonLevel.advanced);
        await progress.recordStudyActivity();
        await pumpApp(tester, const HomeScreen());
        expect(find.text('Start Here →'), findsNothing);
        expect(find.byKey(const ValueKey('continue-learning')), findsNothing);
        await tearDownApp(tester);
      },
    );

    testWidgets('long press on a phase card shows a preview', (tester) async {
      await pumpApp(tester, const HomeScreen());
      final card = find.byType(PhaseCard);
      for (var i = 0; i < 20 && card.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pump();
      }
      // The FAB can cover the card in a small test window, so call the
      // card's long-press handler directly.
      tester.widget<PhaseCard>(card.first).onLongPress!();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('phase-preview')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('phase-preview')),
          matching: find.text(phase1.first.title),
        ),
        findsOneWidget,
      );
      await tearDownApp(tester);
    });
  });

  // ---------------------------------------------------------------------------
  group('polish', () {
    testWidgets('count-up animation reaches the value', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: CountUpText(120, suffix: ' XP')),
      );
      expect(find.text('0 XP'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('120 XP'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('120 XP'), findsOneWidget);
    });

    testWidgets('easter egg: 7 quick taps on the About logo', (tester) async {
      var now = DateTime(2026, 1, 1);
      await pumpApp(tester, AboutScreen(clock: () => now));
      final logo = find.byKey(const ValueKey('about-logo'));

      // Slow taps don't count.
      for (var i = 0; i < 7; i++) {
        await tester.tap(logo);
        now = now.add(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.byKey(const ValueKey('easter-egg')), findsNothing);

      for (var i = 0; i < AboutScreen.secretTaps; i++) {
        await tester.tap(logo);
        now = now.add(const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 150));
      }
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('easter-egg')), findsOneWidget);
      expect(find.byKey(const ValueKey('pk-flag')), findsOneWidget);
      expect(
        find.bySemanticsLabel('Made with love in Pakistan'),
        findsOneWidget,
      );
      expect(
        find.text('Pakistan ka Python developer ban raha hai!'),
        findsOneWidget,
      );
      await tearDownApp(tester);
    });
  });
}
