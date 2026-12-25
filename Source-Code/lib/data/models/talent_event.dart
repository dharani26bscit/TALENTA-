import 'talent_category.dart';

class TalentEvent {
  const TalentEvent({
    required this.id,
    required this.title,
    required this.organizer,
    required this.category,
    required this.venue,
    required this.dateTime,
    required this.summary,
    required this.prize,
    required this.capacity,
    required this.registeredCount,
    required this.accentIndex,
  });

  final String id;
  final String title;
  final String organizer;
  final TalentCategory category;
  final String venue;
  final DateTime dateTime;
  final String summary;
  final String prize;
  final int capacity;
  final int registeredCount;
  final int accentIndex;
}
