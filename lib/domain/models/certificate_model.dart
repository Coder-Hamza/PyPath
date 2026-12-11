import '../../core/constants/app_constants.dart';

/// A phase completion certificate.
class Certificate {
  final int phaseId;
  final String phaseTitle;
  final String name;
  final DateTime date;
  final int topicsMastered;
  final int bestScore;

  const Certificate({
    required this.phaseId,
    required this.phaseTitle,
    required this.name,
    required this.date,
    required this.topicsMastered,
    required this.bestScore,
  });

  /// e.g. "PYP-03-20261212"
  String get serial {
    final d = date;
    final ymd =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    return 'PYP-${phaseId.toString().padLeft(2, '0')}-$ymd';
  }

  Map<String, dynamic> toJson() => {
    'p': phaseId,
    'title': phaseTitle,
    'name': name,
    'date': date.toIso8601String(),
    'topics': topicsMastered,
    'best': bestScore,
  };

  static Certificate? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = (json['p'] as num?)?.toInt();
    final date = DateTime.tryParse(json['date'] as String? ?? '');
    if (id == null || date == null) return null;
    return Certificate(
      phaseId: id,
      phaseTitle: (json['title'] as String?) ?? 'Phase $id',
      name: (json['name'] as String?) ?? AppInfo.defaultDisplayName,
      date: date,
      topicsMastered: (json['topics'] as num?)?.toInt() ?? 0,
      bestScore: (json['best'] as num?)?.toInt() ?? 0,
    );
  }
}
