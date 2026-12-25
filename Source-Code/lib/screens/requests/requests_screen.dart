import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../data/models/skill_request.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/monogram_avatar.dart';
import '../explore/talent_profile_screen.dart';
import 'new_request_sheet.dart';

enum _RequestFilter { incoming, sent, accepted }

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  _RequestFilter _filter = _RequestFilter.incoming;

  Future<void> _openNewRequest() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const NewRequestSheet(),
    );
    if (sent == true && mounted) {
      setState(() => _filter = _RequestFilter.sent);
    }
  }

  List<SkillRequest> _filtered(TalentaController controller) {
    final all = controller.skillRequests;
    switch (_filter) {
      case _RequestFilter.incoming:
        return all
            .where(
              (r) =>
                  r.direction == RequestDirection.incoming &&
                  r.status != RequestStatus.accepted,
            )
            .toList();
      case _RequestFilter.sent:
        return all
            .where((r) => r.direction == RequestDirection.sent)
            .toList();
      case _RequestFilter.accepted:
        return all
            .where((r) => r.status == RequestStatus.accepted)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = _filtered(controller);
    final pendingCount = controller.pendingIncomingRequestsCount;
    final sentCount = controller.skillRequests
        .where((r) => r.direction == RequestDirection.sent)
        .length;
    final acceptedCount = controller.skillRequests
        .where((r) => r.status == RequestStatus.accepted)
        .length;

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
                                'Skill swaps & collaborations · $pendingCount pending',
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
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: SegmentedButton<_RequestFilter>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: _RequestFilter.incoming,
                          label: Text('Inbox ($pendingCount)'),
                        ),
                        ButtonSegment(
                          value: _RequestFilter.sent,
                          label: Text('Sent ($sentCount)'),
                        ),
                        ButtonSegment(
                          value: _RequestFilter.accepted,
                          label: Text('Accepted ($acceptedCount)'),
                        ),
                      ],
                      selected: {_filter},
                      onSelectionChanged: (selection) {
                        setState(() => _filter = selection.first);
                      },
                    ),
                  ),
                ),
                if (items.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyStateView(
                      icon: Icons.mark_email_read_outlined,
                      title: _filter == _RequestFilter.incoming
                          ? 'All caught up'
                          : _filter == _RequestFilter.sent
                          ? 'No sent requests yet'
                          : 'No accepted swaps yet',
                      message: _filter == _RequestFilter.sent
                          ? 'Start a skill swap by sending a request to any campus creator.'
                          : 'Requests and collaborations with fellow creators appear here.',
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
                          onDecline: () {
                            controller.updateRequestStatus(
                              request.id,
                              RequestStatus.declined,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Declined request from ${student.name}',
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

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.studentName,
    required this.studentInitials,
    required this.studentAccent,
    required this.studentDepartment,
    required this.onOpenProfile,
    required this.onAccept,
    required this.onDecline,
    required this.onCancel,
  });

  final SkillRequest request;
  final String studentName;
  final String studentInitials;
  final int studentAccent;
  final String studentDepartment;
  final VoidCallback onOpenProfile;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final (statusLabel, statusBg, statusFg) = switch (request.status) {
      RequestStatus.pending => (
        'Pending',
        scheme.primaryContainer,
        scheme.primary,
      ),
      RequestStatus.accepted => (
        'Accepted',
        const Color(0xFF10B981).withValues(alpha: 0.14),
        const Color(0xFF059669),
      ),
      RequestStatus.declined => (
        'Declined',
        scheme.errorContainer.withValues(alpha: 0.7),
        scheme.error,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusFg,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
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
                    child: OutlinedButton(
                      onPressed: onDecline,
                      child: const Text('Decline'),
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
