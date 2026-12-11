/// Kind of quiz question.
/// * [conceptual] — what / why questions.
/// * [practical]  — "what does this code output?" questions (use [QuizModel.code]).
enum QuizType { conceptual, practical }

/// A single multiple-choice quiz question attached to a topic.
class QuizModel {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;

  /// A nudge shown on request BEFORE the learner answers.
  final String hint;

  final QuizType type;

  /// Optional code snippet shown under the question (practical questions).
  final String code;

  const QuizModel({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
    this.hint = '',
    this.type = QuizType.conceptual,
    this.code = '',
  }) : assert(correctAnswerIndex >= 0);

  bool isCorrect(int selectedIndex) => selectedIndex == correctAnswerIndex;

  String get correctAnswer => options[correctAnswerIndex];

  bool get hasHint => hint.isNotEmpty;

  bool get hasCode => code.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'question': question,
    'options': options,
    'correctAnswerIndex': correctAnswerIndex,
    'explanation': explanation,
    'hint': hint,
    'type': type.name,
    'code': code,
  };

  factory QuizModel.fromJson(Map<String, dynamic> json) => QuizModel(
    question: json['question'] as String,
    options: List<String>.from(json['options'] as List),
    correctAnswerIndex: json['correctAnswerIndex'] as int,
    explanation: json['explanation'] as String,
    hint: (json['hint'] as String?) ?? '',
    type: QuizType.values.firstWhere(
      (t) => t.name == json['type'],
      orElse: () => QuizType.conceptual,
    ),
    code: (json['code'] as String?) ?? '',
  );
}
