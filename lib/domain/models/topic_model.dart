import 'quiz_model.dart';

/// A runnable code example shown in a topic.
class CodeExample {
  /// e.g. "Example 1: Basic" or "Example 2: Real-world — Expense tracker".
  final String title;

  /// One or two sentences describing what the example shows.
  final String description;

  /// Copy-paste runnable code with a comment on every line.
  final String code;

  const CodeExample({
    required this.title,
    required this.description,
    required this.code,
  });
}

/// A common beginner mistake: wrong code → correct code.
class CommonMistake {
  final String title;
  final String wrongCode;
  final String correctCode;
  final String explanation;

  const CommonMistake({
    required this.title,
    required this.wrongCode,
    required this.correctCode,
    required this.explanation,
  });
}

/// One lesson inside a phase.
///
/// Structure: concept explanation ([content]) → [analogy] → [whyImportant]
/// → code [examples] → common [mistakes] → quick [summary] → [quiz].
class TopicModel {
  final String id;
  final String title;

  /// Concept explanation (simple, beginner friendly).
  final String content;

  /// Real-world analogy, e.g. "A variable is like a labelled box…".
  final String analogy;

  /// Why this matters in practice.
  final String whyImportant;

  final List<CodeExample> examples;
  final List<CommonMistake> mistakes;

  /// Quick summary — at most 5 key points.
  final List<String> summary;

  final List<QuizModel> quiz;

  /// Rough reading + practice time, used for the dashboard.
  final int estimatedMinutes;

  final bool isCompleted;

  const TopicModel({
    required this.id,
    required this.title,
    required this.content,
    this.analogy = '',
    this.whyImportant = '',
    this.examples = const [],
    this.mistakes = const [],
    this.summary = const [],
    this.quiz = const [],
    this.estimatedMinutes = 15,
    this.isCompleted = false,
  });

  /// The main (first) code example. Kept for backwards compatibility.
  String get codeExample => examples.isEmpty ? '' : examples.first.code;

  bool get hasQuiz => quiz.isNotEmpty;

  TopicModel copyWith({
    String? id,
    String? title,
    String? content,
    String? analogy,
    String? whyImportant,
    List<CodeExample>? examples,
    List<CommonMistake>? mistakes,
    List<String>? summary,
    List<QuizModel>? quiz,
    int? estimatedMinutes,
    bool? isCompleted,
  }) {
    return TopicModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      analogy: analogy ?? this.analogy,
      whyImportant: whyImportant ?? this.whyImportant,
      examples: examples ?? this.examples,
      mistakes: mistakes ?? this.mistakes,
      summary: summary ?? this.summary,
      quiz: quiz ?? this.quiz,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
