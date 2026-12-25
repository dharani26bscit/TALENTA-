import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/monogram_avatar.dart';
import '../../widgets/showcase_card.dart';
import '../chat/chat_screen.dart';
import '../showcase/showcase_detail_screen.dart';

class TalentProfileScreen extends StatelessWidget {
  const TalentProfileScreen({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final student = controller.studentById(studentId);
    final posts = controller.postsByAuthor(student.id);
    final isFollowing = controller.isStudentFollowed(student.id);
    final followersCount = controller.followersCountFor(student);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final gradient = AppColors.gradientAt(student.accentIndex);

    return Scaffold(
      appBar: AppBar(title: Text(student.name)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 84,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Transform.translate(
                            offset: const Offset(0, -28),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                MonogramAvatar(
                                  initials: student.initials,
                                  accentIndex: student.accentIndex,
                                  radius: 31,
                                  showBorder: true,
                                ),
                                const SizedBox(width: 8),
                                if (!student.isCurrentUser)
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 32),
                                        child: Wrap(
                                          spacing: 6,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            IconButton.outlined(
                                              tooltip:
                                                  'Message ${student.name}',
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) => ChatScreen(
                                                      peerId: student.id,
                                                    ),
                                                  ),
                                                );
                                              },
                                              icon: const Icon(
                                                Icons
                                                    .chat_bubble_outline_rounded,
                                                size: 18,
                                              ),
                                            ),
                                            isFollowing
                                                ? OutlinedButton.icon(
                                                    onPressed: () => controller
                                                        .toggleFollow(
                                                          student.id,
                                                        ),
                                                    style: OutlinedButton
                                                        .styleFrom(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                horizontal: 10,
                                                                vertical: 8,
                                                              ),
                                                          minimumSize:
                                                              Size.zero,
                                                        ),
                                                    icon: const Icon(
                                                      Icons.check_rounded,
                                                      size: 15,
                                                    ),
                                                    label: const Text(
                                                      'Following',
                                                    ),
                                                  )
                                                : FilledButton.icon(
                                                    onPressed: () => controller
                                                        .toggleFollow(
                                                          student.id,
                                                        ),
                                                    style: FilledButton
                                                        .styleFrom(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                horizontal: 12,
                                                                vertical: 8,
                                                              ),
                                                          minimumSize:
                                                              Size.zero,
                                                        ),
                                                    icon: const Icon(
                                                      Icons.person_add_outlined,
                                                      size: 15,
                                                    ),
                                                    label: const Text('Follow'),
                                                  ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  student.name,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                      ),
                                ),
                              ),
                              if (student.isVerified) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.verified_rounded,
                                  size: 20,
                                  color: scheme.primary,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            student.headline,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${student.department} · ${student.year}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            student.bio,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: student.skills.map((skill) {
                              return Chip(label: Text(skill));
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _StatPill(
                                label: 'Skills',
                                value: '${posts.length}',
                              ),
                              const SizedBox(width: 12),
                              _StatPill(
                                label: 'Followers',
                                value: '$followersCount',
                              ),
                              const SizedBox(width: 12),
                              _StatPill(
                                label: 'Focus',
                                value: student.primaryCategory.label,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Offered Skills',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (posts.isEmpty)
                const EmptyStateView(
                  icon: Icons.collections_outlined,
                  title: 'No opportunities yet',
                  message:
                      'This participant has not posted any skill-sharing opportunities yet.',
                )
              else
                ...posts.map(
                  (post) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: ShowcaseCard(
                      post: post,
                      author: student,
                      isLiked: controller.isPostLiked(post.id),
                      isBookmarked: controller.isPostBookmarked(post.id),
                      likesCount: controller.likesCountFor(post),
                      commentsCount: controller.commentsFor(post.id).length,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ShowcaseDetailScreen(postId: post.id),
                          ),
                        );
                      },
                      onAuthorTap: () {},
                      onLike: () => controller.toggleLike(post.id),
                      onBookmark: () => controller.toggleBookmark(post.id),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
