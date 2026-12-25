import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/skill_request.dart';
import '../../state/talenta_controller.dart';
import '../profile/edit_profile_sheet.dart';
import '../profile/saved_skills_screen.dart';
import '../requests/requests_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final user = controller.currentUser;
    final allRequests = controller.skillRequests;
    final activeRequests = allRequests
        .where(
          (r) =>
              r.status == RequestStatus.pending ||
              r.status == RequestStatus.accepted,
        )
        .toList();
    final completedRequests = allRequests
        .where((r) => r.status == RequestStatus.completed)
        .toList();
    final rejectedRequests = allRequests
        .where((r) => r.status == RequestStatus.rejected)
        .toList();

    final totalRequests = allRequests.isEmpty ? 1 : allRequests.length;
    final completedRatio = completedRequests.length / totalRequests;
    final activeRatio = activeRequests.length / totalRequests;

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Edit profile skills',
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                showDragHandle: true,
                builder: (_) => const EditProfileSheet(),
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
            children: [
              // Welcome summary banner
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.24),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${user.name.split(' ').first}\'s Skill Overview',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Track everything you teach, learn, and exchange on Talenta.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // 2x2 Live KPI Cards
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      icon: Icons.auto_awesome_rounded,
                      accent: scheme.primary,
                      value: '${user.skills.length}',
                      label: 'Skills Offered',
                      subtitle: '${controller.myPosts.length} published',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KpiCard(
                      icon: Icons.school_rounded,
                      accent: scheme.secondary,
                      value: '${user.learningSkills.length}',
                      label: 'Skills Learning',
                      subtitle: '${controller.bookmarkedPosts.length} saved',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      icon: Icons.pending_actions_rounded,
                      accent: const Color(0xFF2563EB),
                      value: '${activeRequests.length}',
                      label: 'Active Requests',
                      subtitle:
                          '${controller.pendingIncomingRequestsCount} pending inbox',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KpiCard(
                      icon: Icons.verified_rounded,
                      accent: const Color(0xFF059669),
                      value: '${completedRequests.length}',
                      label: 'Completed Exchanges',
                      subtitle: 'Great momentum!',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Exchange Breakdown Progress Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Exchange Progress',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${allRequests.length} total skill requests tracked locally',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      _ProgressRow(
                        label: 'Active Requests',
                        count: activeRequests.length,
                        ratio: activeRatio,
                        color: const Color(0xFF2563EB),
                      ),
                      const SizedBox(height: 12),
                      _ProgressRow(
                        label: 'Completed Exchanges',
                        count: completedRequests.length,
                        ratio: completedRatio,
                        color: const Color(0xFF7C3AED),
                      ),
                      const SizedBox(height: 12),
                      _ProgressRow(
                        label: 'Rejected',
                        count: rejectedRequests.length,
                        ratio: rejectedRequests.length / totalRequests,
                        color: scheme.error,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Skills Offered Preview Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Skills Offered (${user.skills.length})',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: user.skills.map((skill) {
                          return Chip(
                            label: Text(skill),
                            backgroundColor: scheme.primaryContainer.withValues(
                              alpha: 0.55,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(
                            Icons.school_rounded,
                            size: 18,
                            color: scheme.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Skills Learning (${user.learningSkills.length})',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: user.learningSkills.map((skill) {
                          return Chip(
                            label: Text(skill),
                            backgroundColor: scheme.secondaryContainer
                                .withValues(alpha: 0.55),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Quick action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const RequestsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.inbox_rounded, size: 18),
                      label: const Text('Open Requests'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SavedSkillsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.bookmark_rounded, size: 18),
                      label: const Text('Saved Skills'),
                    ),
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

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.accent,
    required this.value,
    required this.label,
    required this.subtitle,
  });

  final IconData icon;
  final Color accent;
  final String value;
  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: accent, size: 21),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.count,
    required this.ratio,
    required this.color,
  });

  final String label;
  final int count;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (ratio * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '$count ($pct%)',
              style: theme.textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: color.withValues(alpha: 0.14),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
