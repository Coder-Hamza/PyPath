import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pypath/data/content/phases_data.dart';
import 'package:pypath/domain/models/certificate_model.dart';
import 'package:pypath/presentation/screens/certificates_screen.dart';
import 'package:pypath/presentation/screens/progress_card_screen.dart';
import 'package:pypath/presentation/screens/snippets_screen.dart';
import 'package:pypath/services/certificate_service.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:pypath/services/snippet_service.dart';
import 'package:pypath/services/user_prefs_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime now;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 12, 9);
  });

  group('snippets CRUD', () {
    test('add, read, update, delete, restore, persist', () async {
      final s = SnippetService(clock: () => now);
      await s.init();
      expect(s.count, 0);

      final a = await s.add(
        title: '  Hello   world ',
        code: 'print("hi")',
        tags: ['Python', 'python', ' '],
      );
      expect(a.title, 'Hello world');
      expect(a.tags, ['Python'], reason: 'tags trimmed and de-duplicated');
      expect(a.isCustom, isTrue);

      now = now.add(const Duration(minutes: 1));
      final b = await s.add(
        title: 'Select rows',
        code: 'SELECT * FROM users WHERE age > 18;',
        tags: ['SQL'],
        topicId: 'p3_t2',
      );
      expect(s.count, 2);
      expect(s.snippets.first.id, b.id, reason: 'newest first');
      expect(s.byId(a.id)!.code, 'print("hi")');

      now = now.add(const Duration(minutes: 1));
      expect(
        await s.update(
          a.id,
          title: 'Greeting',
          code: 'print("salam")',
          tags: ['Personal'],
        ),
        isTrue,
      );
      final updated = s.byId(a.id)!;
      expect(updated.title, 'Greeting');
      expect(updated.tags, ['Personal']);
      expect(updated.created, a.created);
      expect(updated.updated.isAfter(a.updated), isTrue);
      expect(s.snippets.first.id, a.id, reason: 'edited moves to top');
      expect(await s.update('nope', title: 'x'), isFalse);

      // Saved across restarts.
      final reloaded = SnippetService();
      await reloaded.init();
      expect(reloaded.count, 2);
      expect(reloaded.byId(b.id)!.topicId, 'p3_t2');

      expect(await reloaded.delete(b.id), isTrue);
      expect(await reloaded.delete(b.id), isFalse);
      expect(reloaded.count, 1);
      await reloaded.restore(b);
      expect(reloaded.count, 2);
    });

    test('search by text and tag; tags; duplicates', () async {
      final s = SnippetService(clock: () => now);
      await s.init();
      await s.add(
        title: 'Read CSV',
        code: 'import pandas as pd\ndf = pd.read_csv("a.csv")',
        tags: ['Python'],
      );
      await s.add(
        title: 'Embed text',
        code: 'client.embeddings.create(...)',
        tags: ['AI', 'RAG'],
      );
      await s.add(
        title: 'Join tables',
        code: 'SELECT * FROM a JOIN b ON a.id = b.a_id',
        tags: ['SQL'],
      );

      expect(s.search('').length, 3);
      expect(s.search('PANDAS').single.title, 'Read CSV');
      expect(s.search('join select').single.title, 'Join tables');
      expect(s.search('', tag: 'ai').single.title, 'Embed text');
      expect(
        s.search('rag').single.title,
        'Embed text',
        reason: 'tags are searchable',
      );
      expect(s.search('csv', tag: 'SQL'), isEmpty);
      expect(
        s.allTags,
        containsAll(['Python', 'SQL', 'AI', 'Personal', 'RAG']),
      );
      expect(
        s.containsCode('  SELECT * FROM a JOIN b ON a.id = b.a_id\n'),
        isTrue,
      );

      expect(SnippetService.suggestTag('p3_t1'), 'SQL');
      expect(SnippetService.suggestTag('p7_t2'), 'AI');
      expect(SnippetService.suggestTag('p1_t1'), 'Python');
      expect(SnippetService.suggestTag(null), 'Python');
    });

    testWidgets('snippet editor creates a snippet', (tester) async {
      final s = SnippetService();
      await s.init();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: s,
          child: MaterialApp(
            theme: ThemeData.dark(),
            home: const SnippetsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('New snippet'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('snippet-title')),
        'My loop',
      );
      await tester.enterText(
        find.byKey(const ValueKey('snippet-code')),
        'for i in range(3):\n    print(i)',
      );
      await tester.tap(find.byKey(const ValueKey('snippet-save')));
      await tester.pumpAndSettle();
      expect(s.count, 1);
      expect(s.snippets.single.tags, ['Personal']);
      expect(find.text('My loop'), findsOneWidget);
      expect(find.text('My Snippets (1)'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('snippet-search')),
        'zzz',
      );
      await tester.pump();
      expect(find.text('No matches'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('certificates', () {
    test('issued when a phase is completed, kept after reset', () async {
      final progress = ProgressService(clock: () => now);
      await progress.init();
      final prefs = UserPrefsService();
      await prefs.init();
      await prefs.setUsername('Zara');
      final certs = CertificateService(
        progress: progress,
        prefs: prefs,
        clock: () => now,
      );
      await certs.init();
      expect(certs.count, 0);

      final topics = PhasesData.phases.first.topics;
      for (final (i, t) in topics.indexed) {
        await progress.submitQuiz(
          topicId: t.id,
          correctAnswers: i == 0 ? 4 : 3,
          totalQuestions: 4,
        );
      }
      final c = certs.forPhase(1)!;
      expect(c.name, 'Zara');
      expect(c.topicsMastered, topics.length);
      expect(c.bestScore, 100);
      expect(c.date, now);
      expect(c.serial, 'PYP-01-20261212');
      expect(certs.hasFresh, isTrue);
      expect(certs.takeFresh().single.phaseId, 1);
      expect(certs.hasFresh, isFalse);

      await progress.resetProgress();
      final reloaded = CertificateService(progress: progress, prefs: prefs);
      await reloaded.init();
      expect(reloaded.forPhase(1), isNotNull, reason: 'certificates are kept');
      expect(reloaded.hasFresh, isFalse);
    });

    test('phases completed earlier get a certificate quietly', () async {
      final progress = ProgressService(clock: () => now);
      await progress.init();
      for (final t in PhasesData.phases.first.topics) {
        await progress.submitQuiz(
          topicId: t.id,
          correctAnswers: 2,
          totalQuestions: 4,
        );
      }
      final certs = CertificateService(progress: progress, clock: () => now);
      await certs.init();
      expect(certs.forPhase(1)!.bestScore, 50);
      expect(certs.forPhase(1)!.name, UserPrefsService.defaultDisplayName);
      expect(certs.hasFresh, isFalse);
    });

    testWidgets('certificate renders and captures as PNG', (tester) async {
      final key = GlobalKey();
      final cert = Certificate(
        phaseId: 3,
        phaseTitle: 'SQL & Databases',
        name: 'Hamid',
        date: DateTime(2026, 12, 12),
        topicsMastered: 7,
        bestScore: 100,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: CertificateCard(certificate: cert, name: 'Hamid'),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('CERTIFICATE OF ACHIEVEMENT'), findsOneWidget);
      expect(find.text('Hamid'), findsOneWidget);
      expect(find.text('12 December 2026'), findsOneWidget);
      expect(find.text('Phase 3: SQL & Databases'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final png = await tester.runAsync(
        () => captureBoundaryPng(key, pixelRatio: 2),
      );
      expect(png!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      final width =
          (png[16] << 24) | (png[17] << 16) | (png[18] << 8) | png[19];
      expect(width, (CertificateCard.width * 2).round());
    });
  });
}
