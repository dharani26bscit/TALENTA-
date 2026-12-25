import 'talent_category.dart';

class ShowcasePost {
  const ShowcasePost({
    required this.id,
    required this.authorId,
    required this.title,
    required this.description,
    required this.category,
    required this.tags,
    required this.accentIndex,
    required this.createdAt,
    required this.likesCount,
    this.projectLink,
    this.isFeatured = false,
    this.rating = 4.8,
  });

  final String id;
  final String authorId;
  final String title;
  final String description;
  final TalentCategory category;
  final List<String> tags;
  final int accentIndex;
  final DateTime createdAt;
  final int likesCount;
  final String? projectLink;
  final bool isFeatured;
  final double rating;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorId': authorId,
      'title': title,
      'description': description,
      'category': category.name,
      'tags': tags,
      'accentIndex': accentIndex,
      'createdAt': createdAt.toIso8601String(),
      'likesCount': likesCount,
      'projectLink': projectLink,
      'isFeatured': isFeatured,
      'rating': rating,
    };
  }

  factory ShowcasePost.fromJson(Map<String, dynamic> json) {
    return ShowcasePost(
      id: json['id'] as String? ?? '',
      authorId: json['authorId'] as String? ?? 'me',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: TalentCategory.fromName(json['category'] as String?),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      accentIndex: json['accentIndex'] as int? ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      likesCount: json['likesCount'] as int? ?? 0,
      projectLink: json['projectLink'] as String?,
      isFeatured: json['isFeatured'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
    );
  }
}
