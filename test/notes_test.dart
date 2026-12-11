import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:pypath/presentation/screens/note_editor_screen.dart';
import 'package:pypath/services/notes_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('NotesService', () {
    test('saves, persists, lists and deletes notes', () async {
      var now = DateTime(2026, 5, 1, 10);
      final notes = NotesService(clock: () => now);
      await notes.init();
      expect(notes.count, 0);

      await notes.saveNote('p1_t1', 'Variables are labels on boxes');
      now = DateTime(2026, 5, 1, 11);
      await notes.saveNote('p1_t3', 'f-strings: f"{name}"');

      expect(notes.hasNote('p1_t1'), isTrue);
      expect(notes.hasNote('p1_t2'), isFalse);
      // Most recently edited first.
      expect(notes.allNotes.map((n) => n.topicId), ['p1_t3', 'p1_t1']);

      final prefs = await SharedPreferences.getInstance();
      final raw = jsonDecode(prefs.getString('pypath_notes')!) as Map;
      expect(raw['p1_t1']['text'], 'Variables are labels on boxes');

      final reloaded = NotesService();
      await reloaded.init();
      expect(reloaded.noteText('p1_t3'), 'f-strings: f"{name}"');

      // Saving blank text deletes the note.
      await reloaded.saveNote('p1_t1', '   ');
      expect(reloaded.hasNote('p1_t1'), isFalse);
      expect(reloaded.count, 1);
    });

    test('corrupted saved notes do not crash', () async {
      SharedPreferences.setMockInitialValues({'pypath_notes': '{not json'});
      final notes = NotesService();
      await notes.init();
      expect(notes.count, 0);
    });
  });

  group('NoteEditorScreen auto-save', () {
    Future<NotesService> pumpEditor(WidgetTester tester) async {
      final notes = NotesService();
      await notes.init();
      await tester.pumpWidget(
        ChangeNotifierProvider<NotesService>.value(
          value: notes,
          child: MaterialApp(
            theme: ThemeData.dark(),
            home: const NoteEditorScreen(topicId: 'p2_t1', topicTitle: 'OOP'),
          ),
        ),
      );
      return notes;
    }

    testWidgets('saves 1 second after typing stops (debounced)', (
      tester,
    ) async {
      final notes = await pumpEditor(tester);

      await tester.enterText(find.byKey(const ValueKey('note-field')), 'cl');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.enterText(
        find.byKey(const ValueKey('note-field')),
        'class Dog:',
      );
      await tester.pump(const Duration(milliseconds: 600));
      // 600 ms after the last keystroke: not saved yet.
      expect(notes.hasNote('p2_t1'), isFalse);
      expect(find.text('Saving…'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(notes.noteText('p2_t1'), 'class Dog:');
      expect(find.text('Saved ✓'), findsOneWidget);
    });

    testWidgets('pending text is saved when leaving the screen', (
      tester,
    ) async {
      final notes = await pumpEditor(tester);
      await tester.enterText(
        find.byKey(const ValueKey('note-field')),
        'quick note',
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(notes.hasNote('p2_t1'), isFalse);

      // Leave the screen before the debounce fires.
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(notes.noteText('p2_t1'), 'quick note');
    });
  });
}
