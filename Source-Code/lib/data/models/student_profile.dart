import 'talent_category.dart';

class StudentProfile {
  const StudentProfile({
    required this.id,
    required this.name,
    required this.headline,
    required this.department,
    required this.year,
    required this.bio,
    required this.skills,
    this.learningSkills = const [],
    required this.primaryCategory,
    required this.followersCount,
    required this.accentIndex,
    this.isVerified = false,
    this.isCurrentUser = false,
  });

  final String id;
  final String name;
  final String headline;
  final String department;
  final String year;
  final String bio;
  final List<String> skills;
  final List<String> learningSkills;
  final TalentCategory primaryCategory;
  final int followersCount;
  final int accentIndex;
  final bool isVerified;
  final bool isCurrentUser;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  StudentProfile copyWith({
    String? name,
    String? headline,
    String? department,
    String? year,
    String? bio,
    List<String>? skills,
    List<String>? learningSkills,
    TalentCategory? primaryCategory,
    int? followersCount,
    int? accentIndex,
    bool? isVerified,
    bool? isCurrentUser,
  }) {
    return StudentProfile(
      id: id,
      name: name ?? this.name,
      headline: headline ?? this.headline,
      department: department ?? this.department,
      year: year ?? this.year,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      learningSkills: learningSkills ?? this.learningSkills,
      primaryCategory: primaryCategory ?? this.primaryCategory,
      followersCount: followersCount ?? this.followersCount,
      accentIndex: accentIndex ?? this.accentIndex,
      isVerified: isVerified ?? this.isVerified,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'headline': headline,
      'department': department,
      'year': year,
      'bio': bio,
      'skills': skills,
      'learningSkills': learningSkills,
      'primaryCategory': primaryCategory.name,
      'followersCount': followersCount,
      'accentIndex': accentIndex,
      'isVerified': isVerified,
      'isCurrentUser': isCurrentUser,
    };
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      id: json['id'] as String? ?? 'me',
      name: json['name'] as String? ?? 'Student',
      headline: json['headline'] as String? ?? '',
      department: json['department'] as String? ?? '',
      year: json['year'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      skills: (json['skills'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      learningSkills: (json['learningSkills'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      primaryCategory: TalentCategory.fromName(
        json['primaryCategory'] as String?,
      ),
      followersCount: json['followersCount'] as int? ?? 0,
      accentIndex: json['accentIndex'] as int? ?? 0,
      isVerified: json['isVerified'] as bool? ?? false,
      isCurrentUser: json['isCurrentUser'] as bool? ?? false,
    );
  }
}
