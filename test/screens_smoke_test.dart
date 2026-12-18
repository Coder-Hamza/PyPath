import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:pypath/presentation/screens/certificates_screen.dart';
import 'package:pypath/presentation/screens/chat_screen.dart';
import 'package:pypath/presentation/screens/code_playground_screen.dart';
import 'package:pypath/presentation/screens/daily_challenge_screen.dart';
import 'package:pypath/presentation/screens/home_screen.dart';
import 'package:pypath/presentation/screens/notes_screen.dart';
import 'package:pypath/presentation/screens/roadmap_screen.dart';
import 'package:pypath/presentation/screens/settings_screen.dart';
import 'package:pypath/presentation/screens/snippets_screen.dart';
import 'package:pypath/presentation/screens/topic_screen.dart';
import 'package:pypath/services/certificate_service.dart';
import 'package:pypath/services/chat_service.dart';
import 'package:pypath/services/daily_challenge_service.dart';
import 'package:pypath/services/gemini_client.dart';
import 'package:pypath/services/notes_service.dart';
import 'package:pypath/services/notification_service.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:pypath/services/revision_service.dart';
import 'package:pypath/services/snippet_service.dart';
import 'package:pypath/services/user_prefs_service.dart';
import 'package:pypath/services/xp_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Renders the main screens on a phone-sized surface to catch layout and
/// runtime errors (no network: fonts fall back, Gemini is mocked).
void main() {
  late ProgressService progress;
  late UserPrefsService prefs;
  late NotesService notes;
  late ChatService chat;

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    progress = ProgressService();
    prefs = UserPrefsService();
    notes = NotesService();
    await progress.init();
    await prefs.init();
    await notes.init();
    chat = ChatService(
      client: GeminiClient(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'reply': 'Sure! **Lists** hold items:\n```python\nnums = [1, 2]\nprint(nums)\n```\n- ordered\n- mutable',
            }),
            200,
          ),
        ),
      ),
    );
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2280); // 360 x 760 dp
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: progress),
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider.value(value: notes),
          ChangeNotifierProvider(create: (_) => NotificationService()),
          ChangeNotifierProvider.value(value: chat),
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
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> tearDownScreen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('home renders dashboard, chart, FAB and streak chip', (
    tester,
  ) async {
    await progress.recordStudyActivity();
    await progress.addStudyTime(const Duration(minutes: 12));
    await pumpScreen(tester, const HomeScreen());
    expect(find.text('Ask AI'), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department_rounded), findsWidgets);
    // The weekly chart sits below the new XP / challenge cards.
    await tester.scrollUntilVisible(
      find.text('This week'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('This week'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);
  });

  testWidgets('home shows level, daily challenge and roadmap entry', (
    tester,
  ) async {
    await pumpScreen(tester, const HomeScreen());
    expect(find.byKey(const ValueKey('level-card')), findsOneWidget);
    expect(find.textContaining('Hatchling'), findsOneWidget);
    expect(find.byKey(const ValueKey('daily-challenge-card')), findsOneWidget);
    expect(find.byTooltip('Roadmap'), findsOneWidget);
    expect(find.textContaining('Snippets'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);
  });

  testWidgets('roadmap shows 10 phases and "You are here"', (tester) async {
    await pumpScreen(tester, const RoadmapScreen());
    expect(find.byKey(const ValueKey('roadmap-you-are-here')), findsOneWidget);
    expect(find.byKey(const ValueKey('roadmap-node-1')), findsOneWidget);
    expect(find.text('PHASE 1'), findsOneWidget);
    // Locked phase: tapping explains how to unlock it.
    await tester.tap(find.byKey(const ValueKey('roadmap-node-2')));
    await tester.pump();
    expect(find.textContaining('Finish Phase 1 to unlock'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);
  });

  testWidgets('daily challenge, snippets and certificates screens render', (
    tester,
  ) async {
    await pumpScreen(tester, const DailyChallengeScreen());
    expect(find.textContaining('Challenge'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);

    await pumpScreen(tester, const SnippetsScreen());
    expect(find.text('No snippets yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);

    await pumpScreen(tester, const CertificatesScreen());
    expect(find.textContaining('Certificates (0/10)'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);
  });

  testWidgets('chat sends a message and renders the reply', (tester) async {
    await pumpScreen(tester, const ChatScreen());
    expect(find.text('Assalam-o-Alaikum!'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'What is a list?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('What is a list?'), findsOneWidget);
    expect(find.byTooltip('Copy message'), findsNWidgets(2));
    expect(chat.messages.length, 2);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);
  });

  testWidgets('topic screen shows notes icon and Try it buttons', (
    tester,
  ) async {
    await pumpScreen(tester, const TopicScreen(topicId: 'p1_t1'));
    expect(find.byTooltip('Add notes'), findsOneWidget);
    expect(find.text('Try it'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);
  });

  testWidgets('code playground renders highlighted code and actions', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const CodePlaygroundScreen(
        title: 'Basic',
        code: 'name = "Ali"\nprint(name)',
      ),
    );
    expect(find.text('Explain this code'), findsOneWidget);
    expect(find.text('Open in Replit'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(CodePlaygroundScreen.detectLanguage('SELECT * FROM users;'), 'sql');
    expect(
      CodePlaygroundScreen.detectLanguage('import os\nprint(1)'),
      'python',
    );
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);
  });

  testWidgets('settings and notes screens render', (tester) async {
    await pumpScreen(tester, const SettingsScreen());
    expect(find.text('Gemini API key saved'), findsNothing);
    expect(find.text('Get Free Key'), findsNothing);
    expect(find.text('Study goals'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);

    await notes.saveNote('p1_t2', 'ints and floats');
    await pumpScreen(tester, const NotesScreen());
    expect(find.text('ints and floats'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tearDownScreen(tester);
  });
}
