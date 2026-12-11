/// A saved piece of code in "My Snippets".
class Snippet {
  final String id;
  final String title;
  final String code;
  final List<String> tags;
  final DateTime created;
  final DateTime updated;

  /// Topic it was saved from (null for custom snippets).
  final String? topicId;

  const Snippet({
    required this.id,
    required this.title,
    required this.code,
    this.tags = const [],
    required this.created,
    required this.updated,
    this.topicId,
  });

  bool get isCustom => topicId == null;

  Snippet copyWith({
    String? title,
    String? code,
    List<String>? tags,
    DateTime? updated,
  }) => Snippet(
    id: id,
    title: title ?? this.title,
    code: code ?? this.code,
    tags: tags ?? this.tags,
    created: created,
    updated: updated ?? this.updated,
    topicId: topicId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'code': code,
    'tags': tags,
    'created': created.toIso8601String(),
    'updated': updated.toIso8601String(),
    if (topicId != null) 'topic': topicId,
  };

  static Snippet? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'], code = json['code'];
    if (id is! String || code is! String) return null;
    final created =
        DateTime.tryParse(json['created'] as String? ?? '') ?? DateTime.now();
    return Snippet(
      id: id,
      title: (json['title'] as String?) ?? 'Untitled',
      code: code,
      tags: [
        for (final t in (json['tags'] as List? ?? const []))
          if (t is String) t,
      ],
      created: created,
      updated: DateTime.tryParse(json['updated'] as String? ?? '') ?? created,
      topicId: json['topic'] as String?,
    );
  }
}
