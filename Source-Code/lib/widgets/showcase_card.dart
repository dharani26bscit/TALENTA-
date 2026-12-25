import 'package:material_ui/material_ui.dart';

import '../core/utils/date_formatter.dart';
import '../data/models/showcase_post.dart';
import '../data/models/student_profile.dart';
import 'gradient_banner.dart';
import 'monogram_avatar.dart';

class ShowcaseCard extends StatelessWidget {
  const ShowcaseCard({
    super.key,
    required this.post,
    required this.author,
    required this.isLiked,
    required this.isBookmarked,
    required this.likesCount,
    required this.commentsCount,
    required this.onTap,
    required this.onAuthorTap,
    required this.onLike,
    required this.onBookmark,
    this.enableHero = false,
  });

  final ShowcasePost post;
  final StudentProfile author;
  final bool isLiked;
  final bool isBookmarked;
  final int likesCount;
  final int commentsCount;
  final VoidCallback onTap;
  final VoidCallback onAuthorTap;
  final VoidCallback onLike;
  final VoidCallback onBookmark;
  final bool enableHero;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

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
                accentIndex: post.accentIndex,
                category: post.category,
                height: 148,
                badgeText: post.isFeatured ? 'Featured' : null,
                heroTag: enableHero ? 'post_banner_${post.id}' : null,
                bottomWidget: Text(
                  post.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.18,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: onAuthorTap,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      MonogramAvatar(
                        initials: author.initials,
                        accentIndex: author.accentIndex,
                        radius: 17,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    author.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (author.isVerified) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 15,
                                    color: scheme.primary,
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              '${author.department} · ${DateFormatter.relativeTime(post.createdAt)}',
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                post.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              if (post.tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: post.tags.take(3).map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '#$tag',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 8),
              const Divider(height: 16),
              Row(
                children: [
                  _ActionButton(
                    icon: isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isLiked
                        ? const Color(0xFFEF4444)
                        : scheme.onSurfaceVariant,
                    backgroundColor: isLiked
                        ? const Color(0xFFEF4444).withValues(alpha: 0.12)
                        : scheme.primaryContainer.withValues(alpha: 0.35),
                    label: '$likesCount',
                    onTap: onLike,
                  ),
                  const SizedBox(width: 10),
                  _ActionButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    color: scheme.onSurfaceVariant,
                    backgroundColor: scheme.primaryContainer.withValues(
                      alpha: 0.35,
                    ),
                    label: '$commentsCount',
                    onTap: onTap,
                  ),
                  const Spacer(),
                  IconButton.filledTonal(
                    tooltip: isBookmarked ? 'Remove bookmark' : 'Save showcase',
                    visualDensity: VisualDensity.compact,
                    onPressed: onBookmark,
                    style: IconButton.styleFrom(
                      backgroundColor: isBookmarked
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest.withValues(
                              alpha: 0.5,
                            ),
                    ),
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 19,
                      color: isBookmarked
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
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

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
