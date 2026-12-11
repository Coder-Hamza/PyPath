import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:pypath/presentation/screens/onboarding_screen.dart';
import 'package:pypath/presentation/widgets/onboarding_art.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:pypath/services/user_prefs_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('UserPrefsService defaults and persistence', () async {
    final prefs = UserPrefsService();
    await prefs.init();
    expect(prefs.onboardingDone, isFalse);
    expect(prefs.dailyGoalMinutes, UserPrefsService.defaultDailyGoal);
    expect(prefs.learningGoal, isNull);

    await prefs.completeOnboarding(
      dailyGoalMinutes: 45,
      learningGoal: LearningGoal.freelancing,
    );

    final reloaded = UserPrefsService();
    await reloaded.init();
    expect(reloaded.onboardingDone, isTrue);
    expect(reloaded.dailyGoalMinutes, 45);
    expect(reloaded.learningGoal, LearningGoal.freelancing);
    expect(UserPrefsService.dailyGoalLabel(60), '60 min+');
  });

  testWidgets('3-step onboarding saves the goal and finishes', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final userPrefs = UserPrefsService();
    await userPrefs.init();
    var finished = false;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProgressService()),
          ChangeNotifierProvider.value(value: userPrefs),
        ],
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: OnboardingScreen(onFinished: () => finished = true),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    // Screen 1: welcome.
    expect(find.text('Welcome to PyPath'), findsOneWidget);
    expect(find.byKey(const ValueKey('typewriter')), findsOneWidget);
    expect(find.text('Start Your Journey'), findsOneWidget);
    expect(find.text('Learn Python from Zero to AI Engineer'), findsOneWidget);
    expect(
      find.text('74 topics, quizzes, and AI tutor — all in one app'),
      findsOneWidget,
    );

    // Screen 2: how it works.
    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('How it works'), findsOneWidget);
    expect(find.text('1. Learn'), findsOneWidget);
    expect(find.text('2. Quiz'), findsOneWidget);
    expect(find.text('3. Unlock'), findsOneWidget);

    // Screen 3: set your goal.
    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Your Profile'), findsOneWidget);
    expect(find.text('Current Python level?'), findsOneWidget);
    expect(find.text("Let's Start! 🚀"), findsOneWidget);

    // Can't finish before choosing a goal.
    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await tester.pump();
    expect(finished, isFalse);
    expect(userPrefs.onboardingDone, isFalse);

    Future<void> tapKey(String key) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pump();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pump();
    }

    await tapKey('level-beginner');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('start with Phase 1'), findsOneWidget);
    await tapKey('minutes-60');
    await tapKey('goal-learnAi');
    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await tester.pump(const Duration(milliseconds: 300));

    expect(finished, isTrue);
    expect(userPrefs.onboardingDone, isTrue);
    expect(userPrefs.dailyGoalMinutes, 60);
    expect(userPrefs.learningGoal, LearningGoal.learnAi);
    expect(userPrefs.pythonLevel, PythonLevel.beginner);

    final saved = await SharedPreferences.getInstance();
    expect(saved.getBool('pypath_onboarding_done'), isTrue);
    expect(saved.getString('pypath_learning_goal'), 'learnAi');
    expect(saved.getString('pypath_python_level'), 'beginner');

    // Dispose the looping animations.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Skip jumps straight to the goal screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProgressService()),
          ChangeNotifierProvider(create: (_) => UserPrefsService()),
        ],
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: OnboardingScreen(onFinished: () {}),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Your Profile'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('typewriter types phrases with pauses', () {
    const phrases = ['Learn Python.', 'Build AI.', 'Get Hired.'];
    String at(int ms) =>
        TypewriterText.visibleAt(phrases, Duration(milliseconds: ms));
    expect(at(0), '');
    expect(at(70 * 5), 'Learn');
    expect(at(70 * 13), 'Learn Python.');
    expect(at(70 * 13 + 600), 'Learn Python.', reason: 'pause');
    expect(at(70 * 13 + 650 + 70 * 5), 'Learn Python. Build');
    expect(at(100000), 'Learn Python. Build AI. Get Hired.');
  });
}
