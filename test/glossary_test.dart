import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pypath/data/content/glossary_data.dart';
import 'package:pypath/data/content/phases_data.dart';
import 'package:pypath/presentation/screens/glossary_screen.dart';
import 'package:pypath/services/glossary_service.dart';
import 'package:pypath/services/progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  const required = [
    'Variable',
    'Function',
    'Class',
    'Object',
    'Inheritance',
    'API',
    'JSON',
    'SQL',
    'Database',
    'Machine Learning',
    'Neural Network',
    'LLM',
    'RAG',
    'Vector Database',
    'Embedding',
    'Token',
    'Prompt',
    'Agent',
    'Framework',
    'Library',
    'Module',
    'Package',
    'Decorator',
    'Iterator',
    'Generator',
    'Lambda',
    'Async',
    'Await',
    'Docker',
    'Cloud',
    'Deployment',
    'Git',
    'Repository',
    'Debug',
    'Algorithm',
    'Data Structure',
    'Array',
    'Dictionary',
  ];

  test('glossary has every required term with valid data', () {
    final terms = GlossaryData.terms;
    final names = terms.map((t) => t.term).toSet();
    for (final r in required) {
      expect(names, contains(r), reason: 'missing glossary term "$r"');
    }
    expect(
      terms.map((t) => t.id).toSet().length,
      terms.length,
      reason: 'duplicate ids',
    );

    final topicIds = {
      for (final p in PhasesData.phases)
        for (final t in p.topics) t.id,
    };
    for (final t in terms) {
      expect(t.definition.trim(), isNotEmpty, reason: t.term);
      expect(t.example.trim(), isNotEmpty, reason: t.term);
      expect(t.phaseId, inInclusiveRange(1, 10), reason: t.term);
      if (t.topicId != null) {
        expect(
          topicIds,
          contains(t.topicId),
          reason: '${t.term} → ${t.topicId}',
        );
      }
    }
  });

  test('search: case-insensitive, aliases, ranking, multi-word', () {
    final g = GlossaryService();
    expect(g.search('').length, GlossaryData.terms.length);
    expect(g.search('rag').first.term, 'RAG');
    expect(g.search('DICT').first.term, 'Dictionary');
    expect(g.search('retrieval augmented generation').first.term, 'RAG');
    expect(g.search('vector').first.term, 'Vector Database');
    expect(g.search('large language model').first.term, 'LLM');
    expect(g.search('async').map((t) => t.term).take(2), contains('Async'));
    expect(g.search('zzzz-no-such-term'), isEmpty);
  });

  test('bookmarks persist and filter the search', () async {
    final g = GlossaryService();
    await g.init();
    expect(await g.toggleBookmark('docker'), isTrue);
    expect(g.isBookmarked('docker'), isTrue);
    expect(g.search('', bookmarkedOnly: true).map((t) => t.id), ['docker']);

    final reloaded = GlossaryService();
    await reloaded.init();
    expect(reloaded.isBookmarked('docker'), isTrue);
    expect(await reloaded.toggleBookmark('docker'), isFalse);
    expect(reloaded.bookmarkCount, 0);
  });

  testWidgets('glossary screen searches and expands a term', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final progress = ProgressService();
    await progress.init();
    final glossary = GlossaryService();
    await glossary.init();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: progress),
          ChangeNotifierProvider.value(value: glossary),
        ],
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: const GlossaryScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    await tester.enterText(
      find.byKey(const ValueKey('glossary-search')),
      'embedding',
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Embedding'), findsOneWidget);
    // Tap the term to expand it: example + link to the related topic.
    await tester.tap(find.text('Embedding'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Example'), findsOneWidget);
    expect(find.textContaining('Open topic:'), findsOneWidget);

    await tester.tap(find.byTooltip('Bookmark term').first);
    await tester.pump();
    expect(glossary.isBookmarked('embedding'), isTrue);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
