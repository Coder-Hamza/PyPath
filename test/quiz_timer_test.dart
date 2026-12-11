import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pypath/data/content/phases_data.dart';
import 'package:pypath/presentation/screens/quiz_screen.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProgressService progress;
  final topic = PhasesData.phases.first.topics.first; // p1_t1

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    progress = ProgressService();
    await progress.init();
  });

  Future<void> pumpQuiz(WidgetTester tester, QuizScreen quiz) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: progress,
        child: MaterialApp(theme: ThemeData.dark(), home: quiz),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> disposeQuiz(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('timer counts down; running out marks the answer wrong', (
    tester,
  ) async {
    await pumpQuiz(
      tester,
      QuizScreen(topicId: topic.id, timerEnabled: true, challengeMode: false),
    );

    expect(find.byKey(const ValueKey('quiz-timer-bar')), findsOneWidget);
    expect(find.text('29s'), findsOneWidget); // 1 s already elapsed

    await tester.pump(const Duration(seconds: 10));
    expect(find.text('19s'), findsOneWidget);

    // Let the 30 seconds run out on question 1.
    await tester.pump(const Duration(seconds: 20));
    await tester.pump();
    expect(find.text("Time's up!"), findsOneWidget);
    expect(find.textContaining('Correct answer: '), findsOneWidget);

    // Answer the remaining questions correctly.
    await tapText(tester, 'Next Question');
    for (var i = 1; i < topic.quiz.length; i++) {
      final q = topic.quiz[i];
      await tapText(tester, q.options[q.correctAnswerIndex]);
      await tapText(
        tester,
        i == topic.quiz.length - 1 ? 'See Results' : 'Next Question',
      );
    }
    await tester.pump(const Duration(seconds: 1));

    final expected = (((topic.quiz.length - 1) / topic.quiz.length) * 100)
        .round();
    expect(find.text('$expected%'), findsWidgets);
    // Wrong-answer review lists the timed-out question with the right answer.
    expect(find.text('Review: 1 wrong answer'), findsOneWidget);
    expect(find.textContaining("Time's up (no answer)"), findsOneWidget);

    final history = progress.quizHistory(topic.id);
    expect(history, hasLength(1));
    expect(history.first.percent, expected);
    expect(history.first.challenge, isFalse);
    await disposeQuiz(tester);
  });

  testWidgets('answering stops the timer', (tester) async {
    await pumpQuiz(
      tester,
      QuizScreen(topicId: topic.id, timerEnabled: true, challengeMode: false),
    );
    final q = topic.quiz.first;
    await tapText(tester, q.options[q.correctAnswerIndex]);
    await tester.pump(const Duration(seconds: 40));
    expect(find.text("Time's up!"), findsNothing);
    expect(find.text('Correct!'), findsOneWidget);
    await disposeQuiz(tester);
  });

  testWidgets('timer can be turned off', (tester) async {
    await pumpQuiz(
      tester,
      QuizScreen(topicId: topic.id, timerEnabled: false, challengeMode: false),
    );
    expect(find.byKey(const ValueKey('quiz-timer-bar')), findsNothing);
    await tester.pump(const Duration(seconds: 45));
    expect(find.text("Time's up!"), findsNothing);
    expect(find.text('Show hint'), findsOneWidget);
    await disposeQuiz(tester);
  });

  testWidgets('challenge mode: shuffled order, no hints, timer forced on', (
    tester,
  ) async {
    await pumpQuiz(
      tester,
      QuizScreen(
        topicId: topic.id,
        timerEnabled: false, // ignored: challenge forces the timer
        challengeMode: true,
        random: Random(7),
      ),
    );
    final expectedOrder = List.of(topic.quiz)..shuffle(Random(7));
    expect(find.text(expectedOrder.first.question), findsOneWidget);
    expect(find.text('⚡ CHALLENGE'), findsOneWidget);
    expect(find.text('Show hint'), findsNothing);
    expect(find.byKey(const ValueKey('quiz-timer-bar')), findsOneWidget);
    await disposeQuiz(tester);
  });

  test('quiz history keeps only the last 5 attempts, newest first', () async {
    for (var i = 0; i <= 6; i++) {
      await progress.submitQuiz(
        topicId: 'p1_t2',
        correctAnswers: i % 5,
        totalQuestions: 4,
        challenge: i == 6,
      );
    }
    final history = progress.quizHistory('p1_t2');
    expect(history, hasLength(ProgressService.quizHistoryLimit));
    expect(history.first.challenge, isTrue); // newest first
    expect(history.first.percent, 25); // 6 % 5 = 1 of 4

    final reloaded = ProgressService();
    await reloaded.init();
    expect(reloaded.quizHistory('p1_t2'), hasLength(5));
    expect(reloaded.quizScore('p1_t2'), 100); // personal best kept
  });
}
