import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../data/models/skill_request.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/monogram_avatar.dart';
import '../chat/chat_screen.dart';
import '../explore/talent_profile_screen.dart';
import 'new_request_sheet.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  RequestDirection _direction = RequestDirection.incoming;
  RequestStatus? _statusFilter;

  Future<void> _openNewRequest() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const NewRequestSheet(),
    );
    if (sent == true && mounted) {
      setState(() {
        _direction = RequestDirection.sent;
        _statusFilter = null;
      });
    }
  }

  List<SkillRequest> _byDirection(TalentaController controller) {
    return controller.skillRequests
        .where((r) => r.direction == _direction)
        .toList();
  }

  List<SkillRequest> _filtered(List<SkillRequest> directionItems) {
    if (_statusFilter == null) return directionItems;
    return directionItems.where((r) => r.status == _statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final receivedCount = controller.skillRequests
        .where((r) => r.direction == RequestDirection.incoming)
        .length;
    final sentCount = controller.skillRequests
        .where((r) => r.direction == RequestDirection.sent)
        .length;
    final pendingIncoming = controller.pendingIncomingRequestsCount;

    final directionItems = _byDirection(controller);
    final items = _filtered(directionItems);

    int countStatus(RequestStatus status) =>
        directionItems.where((r) => r.status == status).length;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Requests',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Received & sent skill requests · $pendingIncoming pending',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: _openNewRequest,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('New'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Direction switcher: Received vs Sent
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SegmentedButton<RequestDirection>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: RequestDirection.incoming,
                          icon: const Icon(Icons.call_received_rounded, size: 16),
                          label: Text('Received ($receivedCount)'),
                        ),
                        ButtonSegment(
                          value: RequestDirection.sent,
                          icon: const Icon(Icons.call_made_rounded, size: 16),
                          label: Text('Sent ($sentCount)'),
                        ),
                      ],
                      selected: {_direction},
                      onSelectionChanged: (selection) {
                        setState(() {
                          _direction = selection.first;
                          _statusFilter = null;
                        });
                      },
                    ),
                  ),
                ),
                // Status filter chips: All / Pending / Accepted / Rejected / Completed
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          _StatusFilterChip(
                            label: 'All (${directionItems.length})',
                            selected: _statusFilter == null,
                            color: scheme.primary,
                            onTap: () => setState(() => _statusFilter = null),
                          ),
                          const SizedBox(width: 8),
                          _StatusFilterChip(
                            label: 'Pending (${countStatus(RequestStatus.pending)})',
                            selected: _statusFilter == RequestStatus.pending,
                            color: const Color(0xFF2563EB),
                            onTap: () => setState(
                              () => _statusFilter = RequestStatus.pending,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusFilterChip(
                            label:
                                'Accepted (${countStatus(RequestStatus.accepted)})',
                            selected: _statusFilter == RequestStatus.accepted,
                            color: const Color(0xFF059669),
                            onTap: () => setState(
                              () => _statusFilter = RequestStatus.accepted,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusFilterChip(
                            label:
                                'Rejected (${countStatus(RequestStatus.rejected)})',
                            selected: _statusFilter == RequestStatus.rejected,
                            color: scheme.error,
                            onTap: () => setState(
                              () => _statusFilter = RequestStatus.rejected,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusFilterChip(
                            label:
                                'Completed (${countStatus(RequestStatus.completed)})',
                            selected: _statusFilter == RequestStatus.completed,
                            color: const Color(0xFF7C3AED),
                            onTap: () => setState(
                              () => _statusFilter = RequestStatus.completed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (items.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyStateView(
                      icon: Icons.mark_email_read_outlined,
                      title: 'No matching requests',
                      message: _statusFilter == null
                          ? 'Start a skill swap by sending a request to any campus mentor.'
                          : 'There are no ${_statusFilter!.name} requests in this tab yet.',
                      actionLabel: 'New Request',
                      onAction: _openNewRequest,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final request = items[index];
                        final student = controller.studentById(
                          request.studentId,
                        );
                        return _RequestCard(
                          request: request,
                          studentName: student.name,
                          studentInitials: student.initials,
                          studentAccent: student.accentIndex,
                          studentDepartment: student.department,
                          onOpenProfile: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    TalentProfileScreen(studentId: student.id),
                              ),
                            );
                          },
                          onAccept: () {
                            controller.updateRequestStatus(
                              request.id,
                              RequestStatus.accepted,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Accepted request from ${student.name}!',
                                ),
                              ),
                            );
                          },
                          onReject: () {
                            controller.updateRequestStatus(
                              request.id,
                              RequestStatus.rejected,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Rejected request from ${student.name}',
                                ),
                              ),
                            );
                          },
                          onComplete: () {
                            controller.updateRequestStatus(
                              request.id,
                              RequestStatus.completed,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Marked "${request.skillTopic}" as completed!',
                                ),
                              ),
                            );
                          },
                          onCancel: () {
                            controller.cancelSkillRequest(request.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Request cancelled'),
                              ),
                            );
                          },
                          onChat: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ChatScreen(
                                  peerId: student.id,
                                  topic: request.skillTopic,
                                ),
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

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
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
        fontSize: 12.5,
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

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.studentName,
    required this.studentInitials,
    required this.studentAccent,
    required this.studentDepartment,
    required this.onOpenProfile,
    required this.onAccept,
    required this.onReject,
    required this.onComplete,
    required this.onCancel,
    required this.onChat,
  });

  final SkillRequest request;
  final String studentName;
  final String studentInitials;
  final int studentAccent;
  final String studentDepartment;
  final VoidCallback onOpenProfile;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onComplete;
  final VoidCallback onCancel;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final (statusLabel, statusIcon, statusBg, statusFg) = switch (request
        .status) {
      RequestStatus.pending => (
        'Pending',
        Icons.schedule_rounded,
        const Color(0xFF2563EB).withValues(alpha: 0.14),
        const Color(0xFF2563EB),
      ),
      RequestStatus.accepted => (
        'Accepted',
        Icons.check_circle_outline_rounded,
        const Color(0xFF10B981).withValues(alpha: 0.14),
        const Color(0xFF059669),
      ),
      RequestStatus.rejected => (
        'Rejected',
        Icons.cancel_outlined,
        scheme.errorContainer.withValues(alpha: 0.7),
        scheme.error,
      ),
      RequestStatus.completed => (
        'Completed',
        Icons.verified_rounded,
        const Color(0xFF7C3AED).withValues(alpha: 0.14),
        const Color(0xFF7C3AED),
      ),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onOpenProfile,
              borderRadius: BorderRadius.circular(14),
              child: Row(
                children: [
                  MonogramAvatar(
                    initials: studentInitials,
                    accentIndex: studentAccent,
                    radius: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          studentName,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '$studentDepartment · ${DateFormatter.relativeTime(request.createdAt)}',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 13, color: statusFg),
                        const SizedBox(width: 4),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusFg,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  request.category.icon,
                  size: 16,
                  color: scheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    request.skillTopic,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              request.message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (request.direction == RequestDirection.incoming &&
                request.status == RequestStatus.pending) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReject,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: scheme.error,
                      ),
                      label: Text(
                        'Reject',
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onAccept,
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ] else if (request.status == RequestStatus.accepted) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onChat,
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 16,
                      ),
                      label: const Text('Chat'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: onComplete,
                      icon: const Icon(Icons.task_alt_rounded, size: 17),
                      label: const Text('Complete'),
                    ),
                  ),
                ],
              ),
            ] else if (request.status == RequestStatus.completed) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: onChat,
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 16,
                  ),
                  label: const Text('View Chat'),
                ),
              ),
            ] else if (request.direction == RequestDirection.sent &&
                request.status == RequestStatus.pending) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onCancel,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 17,
                    color: scheme.error,
                  ),
                  label: Text(
                    'Cancel Request',
                    style: TextStyle(color: scheme.error),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
