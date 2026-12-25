import 'package:material_ui/material_ui.dart';

import '../../data/models/talent_event.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/event_card.dart';
import 'event_detail_screen.dart';

enum _EventFilter { all, upcoming, registered }

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, this.showBackButton = false});

  final bool showBackButton;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  _EventFilter _filter = _EventFilter.all;

  List<TalentEvent> _filteredEvents(TalentaController controller) {
    final now = DateTime.now();
    return controller.events.where((event) {
      switch (_filter) {
        case _EventFilter.all:
          return true;
        case _EventFilter.upcoming:
          return event.dateTime.isAfter(now);
        case _EventFilter.registered:
          return controller.isEventRegistered(event.id);
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filtered = _filteredEvents(controller);
    final registeredCount = controller.registeredEvents.length;

    return Scaffold(
      appBar: widget.showBackButton
          ? AppBar(title: const Text('Community Events'))
          : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Community Events',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Workshops, jams & skill sessions · $registeredCount registered',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: SegmentedButton<_EventFilter>(
                      segments: [
                        const ButtonSegment(
                          value: _EventFilter.all,
                          label: Text('All'),
                        ),
                        const ButtonSegment(
                          value: _EventFilter.upcoming,
                          label: Text('Upcoming'),
                        ),
                        ButtonSegment(
                          value: _EventFilter.registered,
                          label: Text('Joined ($registeredCount)'),
                        ),
                      ],
                      selected: {_filter},
                      onSelectionChanged: (selection) {
                        setState(() => _filter = selection.first);
                      },
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyStateView(
                      icon: Icons.event_busy_outlined,
                      title: 'No joined events yet',
                      message:
                          'Explore upcoming community sessions and register with one tap to reserve your spot.',
                      actionLabel: 'Browse All',
                      onAction: () =>
                          setState(() => _filter = _EventFilter.all),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final event = filtered[index];
                        final isRegistered = controller.isEventRegistered(
                          event.id,
                        );
                        return EventCard(
                          event: event,
                          enableHero: true,
                          registeredCount: controller.registeredCountFor(event),
                          isRegistered: isRegistered,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    EventDetailScreen(eventId: event.id),
                              ),
                            );
                          },
                          onToggleRegister: () {
                            controller.toggleEventRegistration(event.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isRegistered
                                      ? 'Registration cancelled for ${event.title}'
                                      : 'Registered for ${event.title}!',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
