class MatchResult {
  final String id;
  final String content;
  final DateTime createdAt;
  final double similarity;
  final int linkCount;
  final bool isLinked;

  const MatchResult({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.similarity,
    required this.linkCount,
    required this.isLinked,
  });

  factory MatchResult.fromJson(Map<String, dynamic> json) {
    return MatchResult(
      id: json['id'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      similarity: (json['similarity'] as num).toDouble(),
      linkCount: (json['link_count'] as num?)?.toInt() ?? 0,
      isLinked: json['is_linked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'similarity': similarity,
      'link_count': linkCount,
      'is_linked': isLinked,
    };
  }

  MatchResult copyWith({
    String? id,
    String? content,
    DateTime? createdAt,
    double? similarity,
    int? linkCount,
    bool? isLinked,
  }) {
    return MatchResult(
      id: id ?? this.id,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      similarity: similarity ?? this.similarity,
      linkCount: linkCount ?? this.linkCount,
      isLinked: isLinked ?? this.isLinked,
    );
  }
}
