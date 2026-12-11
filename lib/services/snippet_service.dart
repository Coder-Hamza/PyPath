import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/local/snippets_local.dart';
import '../domain/models/difficulty.dart';
import '../domain/models/snippet_model.dart';

/// "My Snippets": a personal code library stored on the device (and in the
/// local JSON backup, like everything under the `pypath_` prefix).
class SnippetService extends ChangeNotifier {
  static const List<String> defaultTags = ['Python', 'SQL', 'AI', 'Personal'];
  static const int maxTitleLength = 60;

  final DateTime Function() _now;
  SnippetService({DateTime Function()? clock, SnippetsLocal? local})
    : _now = clock ?? DateTime.now,
      _local = local ?? SnippetsLocal();

  final SnippetsLocal _local;
  final List<Snippet> _snippets = [];
  int _seq = 0;

  Future<void> init() async {
    final raw = await _local.read();
    _snippets.clear();
    if (raw != null) {
      try {
        for (final item in jsonDecode(raw) as List) {
          final s = Snippet.fromJson(item);
          if (s != null) _snippets.add(s);
        }
      } catch (_) {
        /* corrupt data: start empty */
      }
    }
    notifyListeners();
  }

  Future<void> reload() async {
    await _local.reload();
    await init();
  }

  /// Newest (last edited) first.
  List<Snippet> get snippets => List.unmodifiable(
    List.of(_snippets)..sort((a, b) => b.updated.compareTo(a.updated)),
  );

  int get count => _snippets.length;

  Snippet? byId(String id) {
    for (final s in _snippets) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// True when exactly this code is already saved.
  bool containsCode(String code) =>
      _snippets.any((s) => s.code.trim() == code.trim());

  /// Default tags plus any custom tags in use.
  List<String> get allTags {
    final tags = [...defaultTags];
    for (final s in _snippets) {
      for (final t in s.tags) {
        if (!tags.any((x) => x.toLowerCase() == t.toLowerCase())) tags.add(t);
      }
    }
    return tags;
  }

  /// A sensible tag for code saved from a topic: SQL (phase 3), AI
  /// (phases 5–8), otherwise Python.
  static String suggestTag(String? topicId) {
    final m = RegExp(r'^p(\d+)_').firstMatch(topicId ?? '');
    final phase = int.tryParse(m?.group(1) ?? '');
    if (phase == 3) return 'SQL';
    if (phase != null && phase >= 5 && phase <= 8) return 'AI';
    return 'Python';
  }

  static Difficulty? difficultyOf(Snippet s) =>
      s.topicId == null ? null : Difficulty.forTopicId(s.topicId!);

  /// Case-insensitive search in title, code and tags; optionally only
  /// snippets with [tag].
  List<Snippet> search(String query, {String? tag}) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty);
    return snippets.where((s) {
      if (tag != null &&
          !s.tags.any((t) => t.toLowerCase() == tag.toLowerCase())) {
        return false;
      }
      final hay = '${s.title} ${s.tags.join(' ')} ${s.code}'.toLowerCase();
      return words.every(hay.contains);
    }).toList();
  }

  Future<Snippet> add({
    required String title,
    required String code,
    List<String> tags = const [],
    String? topicId,
  }) async {
    final now = _now();
    final snippet = Snippet(
      id: '${now.microsecondsSinceEpoch}_${_seq++}',
      title: _cleanTitle(title),
      code: code,
      tags: _cleanTags(tags),
      created: now,
      updated: now,
      topicId: topicId,
    );
    _snippets.add(snippet);
    await _save();
    notifyListeners();
    return snippet;
  }

  Future<bool> update(
    String id, {
    String? title,
    String? code,
    List<String>? tags,
  }) async {
    final i = _snippets.indexWhere((s) => s.id == id);
    if (i < 0) return false;
    _snippets[i] = _snippets[i].copyWith(
      title: title == null ? null : _cleanTitle(title),
      code: code,
      tags: tags == null ? null : _cleanTags(tags),
      updated: _now(),
    );
    await _save();
    notifyListeners();
    return true;
  }

  Future<bool> delete(String id) async {
    final before = _snippets.length;
    _snippets.removeWhere((s) => s.id == id);
    if (_snippets.length == before) return false;
    await _save();
    notifyListeners();
    return true;
  }

  /// Puts a deleted snippet back (undo).
  Future<void> restore(Snippet snippet) async {
    if (byId(snippet.id) != null) return;
    _snippets.add(snippet);
    await _save();
    notifyListeners();
  }

  String _cleanTitle(String title) {
    final t = title.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (t.isEmpty) return 'Untitled snippet';
    return t.length > maxTitleLength ? t.substring(0, maxTitleLength) : t;
  }

  List<String> _cleanTags(List<String> tags) {
    final out = <String>[];
    for (final t in tags) {
      final c = t.trim();
      if (c.isNotEmpty && !out.any((x) => x.toLowerCase() == c.toLowerCase())) {
        out.add(c);
      }
    }
    return out;
  }

  Future<void> _save() async {
    await _local.write(jsonEncode(_snippets.map((s) => s.toJson()).toList()));
  }
}
