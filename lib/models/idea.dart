class Idea {
  final String id;
  final String userId;
  final String content;
  final DateTime createdAt;
  final String? languageCode;

  const Idea({
    required this.id,
    required this.userId,
    required this.content,
    required this.createdAt,
    this.languageCode,
  });

  factory Idea.fromJson(Map<String, dynamic> json) {
    return Idea(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      languageCode: json['language_code'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'language_code': languageCode,
    };
  }
}
