import 'talent_category.dart';

enum RequestStatus { pending, accepted, rejected, completed }

enum RequestDirection { incoming, sent }

class SkillRequest {
  const SkillRequest({
    required this.id,
    required this.studentId,
    required this.skillTopic,
    required this.message,
    required this.category,
    required this.direction,
    required this.createdAt,
    this.status = RequestStatus.pending,
  });

  final String id;
  final String studentId;
  final String skillTopic;
  final String message;
  final TalentCategory category;
  final RequestDirection direction;
  final DateTime createdAt;
  final RequestStatus status;

  SkillRequest copyWith({
    RequestStatus? status,
  }) {
    return SkillRequest(
      id: id,
      studentId: studentId,
      skillTopic: skillTopic,
      message: message,
      category: category,
      direction: direction,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'skillTopic': skillTopic,
      'message': message,
      'category': category.name,
      'direction': direction.name,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
    };
  }

  factory SkillRequest.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'] as String?;
    final parsedStatus = rawStatus == 'declined'
        ? RequestStatus.rejected
        : RequestStatus.values.firstWhere(
            (s) => s.name == rawStatus,
            orElse: () => RequestStatus.pending,
          );

    return SkillRequest(
      id: json['id'] as String? ?? '',
      studentId: json['studentId'] as String? ?? 's1',
      skillTopic: json['skillTopic'] as String? ?? '',
      message: json['message'] as String? ?? '',
      category: TalentCategory.fromName(json['category'] as String?),
      direction: RequestDirection.values.firstWhere(
        (d) => d.name == json['direction'],
        orElse: () => RequestDirection.sent,
      ),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      status: parsedStatus,
    );
  }
}
