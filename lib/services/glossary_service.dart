import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content/glossary_data.dart';
import '../domain/models/glossary_term.dart';

/// Glossary search and bookmarked terms.
class GlossaryService extends ChangeNotifier {
  static const String _bookmarksKey = 'pypath_glossary_bookmarks';

  final List<GlossaryTerm> terms;
  GlossaryService({List<GlossaryTerm>? terms})
    : terms = terms ?? GlossaryData.terms;

  SharedPreferences? _prefs;
  final Set<String> _bookmarks = {};

  Future<void> init() async {
    final prefs = _prefs = await SharedPreferences.getInstance();
    _bookmarks
      ..clear()
      ..addAll(prefs.getStringList(_bookmarksKey) ?? const []);
    notifyListeners();
  }

  bool isBookmarked(String id) => _bookmarks.contains(id);

  int get bookmarkCount => terms.where((t) => _bookmarks.contains(t.id)).length;

  Future<bool> toggleBookmark(String id) async {
    final now = !_bookmarks.remove(id);
    if (now) _bookmarks.add(id);
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setStringList(_bookmarksKey, _bookmarks.toList());
    notifyListeners();
    return now;
  }

  GlossaryTerm? byId(String id) {
    for (final t in terms) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Searches term names, aliases and definitions (case-insensitive; every
  /// word must match). Ranking: exact term → term starts with → exact
  /// alias → term contains → alias contains → definition. Empty query returns all terms (A-Z).
  /// With [bookmarkedOnly], only bookmarked terms are returned.
  List<GlossaryTerm> search(String query, {bool bookmarkedOnly = false}) {
    final pool = bookmarkedOnly
        ? terms.where((t) => _bookmarks.contains(t.id)).toList()
        : List.of(terms);
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return pool
        ..sort((a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()));
    }
    return searchTerms(pool, q);
  }

  static List<GlossaryTerm> searchTerms(List<GlossaryTerm> pool, String query) {
    final q = query.trim().toLowerCase();
    final words = q.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final scored = <(int, GlossaryTerm)>[];
    for (final t in pool) {
      final name = t.term.toLowerCase();
      final aliases = t.aliases.map((a) => a.toLowerCase()).join(' | ');
      final def = t.definition.toLowerCase();
      final all = '$name | $aliases | $def';
      if (!words.every(all.contains)) continue;
      final int rank;
      if (name == q) {
        rank = 0; // exact term
      } else if (name.startsWith(q)) {
        rank = 1; // term starts with the query
      } else if (t.aliases.any((a) => a.toLowerCase() == q)) {
        rank = 2; // exact alias / abbreviation
      } else if (words.every(name.contains)) {
        rank = 3;
      } else if (words.every('$name $aliases'.contains)) {
        rank = 4;
      } else {
        rank = 5; // definition only
      }
      scored.add((rank, t));
    }
    scored.sort((a, b) {
      final r = a.$1.compareTo(b.$1);
      return r != 0
          ? r
          : a.$2.term.toLowerCase().compareTo(b.$2.term.toLowerCase());
    });
    return scored.map((e) => e.$2).toList();
  }
}
