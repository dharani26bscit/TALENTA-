class ShowcaseComment {
  const ShowcaseComment({
    required this.id,
    required this.postId,
    required this.authorName,
    required this.authorInitials,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String postId;
  final String authorName;
  final String authorInitials;
  final String body;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'authorName': authorName,
      'authorInitials': authorInitials,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ShowcaseComment.fromJson(Map<String, dynamic> json) {
    return ShowcaseComment(
      id: json['id'] as String? ?? '',
      postId: json['postId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Student',
      authorInitials: json['authorInitials'] as String? ?? 'ST',
      body: json['body'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
