enum NotificationType { request, accepted, completed }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.studentId,
    required this.createdAt,
    this.relatedTopic,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String studentId;
  final DateTime createdAt;
  final String? relatedTopic;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      body: body,
      studentId: studentId,
      createdAt: createdAt,
      relatedTopic: relatedTopic,
      isRead: isRead ?? this.isRead,
    );
  }
}
