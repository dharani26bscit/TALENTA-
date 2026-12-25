import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../data/models/app_notification.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../chat/chat_screen.dart';
import '../explore/talent_profile_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationType? _filter;

  void _openNotification(
    TalentaController controller,
    AppNotification notification,
  ) {
    controller.markNotificationRead(notification.id);

    if (notification.type == NotificationType.request) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TalentProfileScreen(studentId: notification.studentId),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          peerId: notification.studentId,
          topic: notification.relatedTopic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final all = controller.notifications;
    final unreadCount = controller.unreadNotificationsCount;
    final filtered = _filter == null
        ? all
        : all.where((n) => n.type == _filter).toList();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    int countType(NotificationType type) =>
        all.where((n) => n.type == type).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          unreadCount > 0 ? 'Notifications ($unreadCount)' : 'Notifications',
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () {
                controller.markAllNotificationsRead();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All notifications marked as read'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  children: [
                    _TypeChip(
                      label: 'All (${all.length})',
                      selected: _filter == null,
                      color: scheme.primary,
                      onTap: () => setState(() => _filter = null),
                    ),
                    const SizedBox(width: 8),
                    _TypeChip(
                      label: 'Requests (${countType(NotificationType.request)})',
                      selected: _filter == NotificationType.request,
                      color: const Color(0xFF2563EB),
                      onTap: () =>
                          setState(() => _filter = NotificationType.request),
                    ),
                    const SizedBox(width: 8),
                    _TypeChip(
                      label:
                          'Accepted (${countType(NotificationType.accepted)})',
                      selected: _filter == NotificationType.accepted,
                      color: const Color(0xFF059669),
                      onTap: () =>
                          setState(() => _filter = NotificationType.accepted),
                    ),
                    const SizedBox(width: 8),
                    _TypeChip(
                      label:
                          'Completed (${countType(NotificationType.completed)})',
                      selected: _filter == NotificationType.completed,
                      color: const Color(0xFF7C3AED),
                      onTap: () =>
                          setState(() => _filter = NotificationType.completed),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.notifications_none_rounded,
                        title: 'No notifications yet',
                        message:
                            'Skill requests, acceptances, and completed exchanges will appear here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final (icon, color, badgeLabel) = switch (item.type) {
                            NotificationType.request => (
                              Icons.inbox_rounded,
                              const Color(0xFF2563EB),
                              'Request',
                            ),
                            NotificationType.accepted => (
                              Icons.check_circle_rounded,
                              const Color(0xFF059669),
                              'Accepted',
                            ),
                            NotificationType.completed => (
                              Icons.verified_rounded,
                              const Color(0xFF7C3AED),
                              'Completed',
                            ),
                          };

                          return Card(
                            color: item.isRead
                                ? theme.cardTheme.color
                                : scheme.primaryContainer.withValues(
                                    alpha: 0.30,
                                  ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _openNotification(controller, item),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(icon, color: color, size: 22),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: color.withValues(
                                                    alpha: 0.14,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Text(
                                                  badgeLabel,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: color,
                                                  ),
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                DateFormatter.relativeTime(
                                                  item.createdAt,
                                                ),
                                                style:
                                                    theme.textTheme.labelSmall,
                                              ),
                                              if (!item.isRead) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    color: scheme.primary,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            item.title,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: item.isRead
                                                      ? FontWeight.w600
                                                      : FontWeight.w800,
                                                ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            item.body,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                  height: 1.38,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      selected: selected,
      showCheckmark: false,
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? Colors.white : scheme.onSurfaceVariant,
      ),
      selectedColor: color,
      backgroundColor: scheme.surfaceContainerLowest,
      side: BorderSide(
        color: selected ? color : scheme.outlineVariant.withValues(alpha: 0.8),
      ),
      onSelected: (_) => onTap(),
    );
  }
}
