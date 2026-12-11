import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/local/notes_local.dart';

/// A learner's personal note on one topic.
class TopicNote {
  final String topicId;
  final String text;
  final DateTime updatedAt;

  const TopicNote({
    required this.topicId,
    required this.text,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'updated': updatedAt.toIso8601String(),
  };

  static TopicNote? fromJson(String topicId, Object? json) {
    if (json is! Map) return null;
    final text = json['text'];
    if (text is! String || text.trim().isEmpty) return null;
    return TopicNote(
      topicId: topicId,
      text: text,
      updatedAt:
          DateTime.tryParse('${json['updated']}') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// Personal topic notes, saved by [NotesLocal] as one JSON map:
/// `{ "p1_t1": { "text": "...", "updated": "2026-12-11T10:00:00" } }`.
class NotesService extends ChangeNotifier {
  final DateTime Function() _now;
  NotesService({DateTime Function()? clock, NotesLocal? local})
    : _now = clock ?? DateTime.now,
      _local = local ?? NotesLocal();

  final NotesLocal _local;
  final Map<String, TopicNote> _notes = {};

  Future<void> init() async {
    final raw = await _local.read();
    _notes.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((id, value) {
          final note = TopicNote.fromJson(id, value);
          if (note != null) _notes[id] = note;
        });
      } catch (_) {
        // Corrupted value: start with no notes instead of crashing.
      }
    }
    notifyListeners();
  }

  bool hasNote(String topicId) => _notes.containsKey(topicId);

  /// The note text for a topic ('' if none).
  String noteText(String topicId) => _notes[topicId]?.text ?? '';

  TopicNote? noteFor(String topicId) => _notes[topicId];

  int get count => _notes.length;

  /// All notes, most recently edited first.
  List<TopicNote> get allNotes =>
      _notes.values.toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  /// Saves (or, when [text] is blank, deletes) the note for [topicId].
  Future<void> saveNote(String topicId, String text) async {
    final existing = _notes[topicId];
    if (text.trim().isEmpty) {
      if (existing == null) return;
      _notes.remove(topicId);
    } else {
      if (existing != null && existing.text == text) return;
      _notes[topicId] = TopicNote(
        topicId: topicId,
        text: text,
        updatedAt: _now(),
      );
    }
    await _local.write(
      jsonEncode({for (final n in _notes.values) n.topicId: n.toJson()}),
    );
    notifyListeners();
  }

  Future<void> deleteNote(String topicId) => saveNote(topicId, '');
}
