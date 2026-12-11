/// One entry of the Python / AI glossary.
class GlossaryTerm {
  /// Stable id, lowercase with dashes, e.g. "vector-database".
  final String id;

  /// The term as shown, e.g. "Vector Database".
  final String term;

  /// Simple 1-2 line definition (beginner-friendly).
  final String definition;

  /// A short example: code or a real-world comparison.
  final String example;

  /// True when [example] is code (rendered in a code block).
  final bool exampleIsCode;

  /// The phase (1-10) where the term is mainly taught.
  final int phaseId;

  /// The most related topic id (e.g. "p7_t2"), or null if none fits.
  final String? topicId;

  /// Extra words that should match in search (e.g. "dict" for Dictionary).
  final List<String> aliases;

  const GlossaryTerm({
    required this.id,
    required this.term,
    required this.definition,
    required this.example,
    required this.phaseId,
    this.exampleIsCode = false,
    this.topicId,
    this.aliases = const [],
  });
}
