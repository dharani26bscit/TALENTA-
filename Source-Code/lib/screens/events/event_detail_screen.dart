import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/gradient_banner.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final event = controller.events
        .where((e) => e.id == eventId)
        .firstOrNull;

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Event')),
        body: const Center(child: Text('Event not found.')),
      );
    }

    final isRegistered = controller.isEventRegistered(event.id);
    final registeredCount = controller.registeredCountFor(event);
    final seatsLeft = (event.capacity - registeredCount).clamp(0, event.capacity);
    final progress = (registeredCount / event.capacity).clamp(0.0, 1.0);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Event Details')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    GradientBanner(
                      accentIndex: event.accentIndex,
                      category: event.category,
                      height: 196,
                      borderRadius: BorderRadius.circular(24),
                      badgeText: isRegistered ? 'Registered' : 'Open',
                      heroTag: 'event_banner_${event.id}',
                      bottomWidget: Text(
                        event.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Icons.calendar_today_rounded,
                              label: 'Schedule',
                              value: DateFormatter.dateAndTime(event.dateTime),
                            ),
                            const Divider(height: 22),
                            _InfoRow(
                              icon: Icons.location_on_outlined,
                              label: 'Venue',
                              value: event.venue,
                            ),
                            const Divider(height: 22),
                            _InfoRow(
                              icon: Icons.groups_outlined,
                              label: 'Organizer',
                              value: event.organizer,
                            ),
                            const Divider(height: 22),
                            _InfoRow(
                              icon: Icons.emoji_events_outlined,
                              label: 'Rewards',
                              value: event.prize,
                              valueColor: scheme.secondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'About this event',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.summary,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Seat Availability',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '$seatsLeft seats left',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor: scheme.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isRegistered
                                      ? scheme.tertiary
                                      : scheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$registeredCount of ${event.capacity} students registered',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                border: Border(
                  top: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: SizedBox(
                    width: double.infinity,
                    child: isRegistered
                        ? OutlinedButton.icon(
                            onPressed: () {
                              controller.toggleEventRegistration(event.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Cancelled registration for ${event.title}',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.check_circle_outline_rounded),
                            label: const Text('Registered — Tap to cancel'),
                          )
                        : FilledButton.icon(
                            onPressed: () {
                              controller.toggleEventRegistration(event.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'You are registered for ${event.title}!',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.how_to_reg_rounded),
                            label: const Text('Reserve My Spot'),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 19, color: scheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
