import 'package:material_ui/material_ui.dart';

import '../core/utils/date_formatter.dart';
import '../data/models/talent_event.dart';
import 'gradient_banner.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.registeredCount,
    required this.isRegistered,
    required this.onTap,
    required this.onToggleRegister,
    this.enableHero = false,
  });

  final TalentEvent event;
  final int registeredCount;
  final bool isRegistered;
  final VoidCallback onTap;
  final VoidCallback onToggleRegister;
  final bool enableHero;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = (registeredCount / event.capacity).clamp(0.0, 1.0);
    final seatsLeft = (event.capacity - registeredCount).clamp(0, event.capacity);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientBanner(
                accentIndex: event.accentIndex,
                category: event.category,
                height: 112,
                badgeText: isRegistered ? 'Registered' : DateFormatter.dateAndTime(event.dateTime),
                heroTag: enableHero ? 'event_banner_${event.id}' : null,
                bottomWidget: Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      event.venue,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 16,
                    color: scheme.secondary,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      event.prize,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Hosted by ${event.organizer}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: scheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isRegistered ? scheme.tertiary : scheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$registeredCount / ${event.capacity} joined · $seatsLeft left',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isRegistered)
                    OutlinedButton.icon(
                      onPressed: onToggleRegister,
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Registered'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                      ),
                    )
                  else
                    FilledButton(
                      onPressed: onToggleRegister,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                      ),
                      child: const Text('Register'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
