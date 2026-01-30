class IdeaLink {
  final String id;
  final String sourceIdeaId;
  final String targetIdeaId;
  final DateTime createdAt;

  const IdeaLink({
    required this.id,
    required this.sourceIdeaId,
    required this.targetIdeaId,
    required this.createdAt,
  });

  factory IdeaLink.fromJson(Map<String, dynamic> json) {
    return IdeaLink(
      id: json['id'] as String,
      sourceIdeaId: json['source_idea_id'] as String,
      targetIdeaId: json['target_idea_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'source_idea_id': sourceIdeaId,
      'target_idea_id': targetIdeaId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
