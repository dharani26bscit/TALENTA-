import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/showcase_post.dart';
import '../../data/models/student_profile.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/gradient_banner.dart';
import '../../widgets/monogram_avatar.dart';
import '../explore/talent_profile_screen.dart';
import '../requests/request_to_learn_sheet.dart';

class ShowcaseDetailScreen extends StatefulWidget {
  const ShowcaseDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  State<ShowcaseDetailScreen> createState() => _ShowcaseDetailScreenState();
}

class _ShowcaseDetailScreenState extends State<ShowcaseDetailScreen> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitComment(TalentaController controller) {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    controller.addComment(postId: widget.postId, body: text);
    _commentController.clear();
    FocusScope.of(context).unfocus();
  }

  Future<void> _openRequestToLearnSheet({
    required TalentaController controller,
    required ShowcasePost post,
    required StudentProfile mentor,
  }) async {
    if (post.authorId == controller.currentUser.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This is your own skill! Others can request to learn from here.',
          ),
        ),
      );
      return;
    }

    final method = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => RequestToLearnSheet(post: post, mentor: mentor),
    );

    if (method != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Request sent to ${mentor.name} ($method)! View it in Requests.',
          ),
        ),
      );
    }
  }

  void _requestLearningOption({
    required TalentaController controller,
    required ShowcasePost post,
    required String mentorId,
    required String mentorName,
    required String optionLabel,
    required String message,
  }) {
    if (post.authorId == controller.currentUser.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This is your own skill! Others can request it from here.'),
        ),
      );
      return;
    }

    controller.sendSkillRequest(
      studentId: mentorId,
      skillTopic: '${post.title} ($optionLabel)',
      message: message,
      category: post.category,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$optionLabel request sent to $mentorName! Check Requests.'),
      ),
    );
  }

  Future<void> _confirmDelete(
    TalentaController controller,
    ShowcasePost post,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete skill?'),
        content: Text(
          '“${post.title}” will be removed from your profile and feed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      controller.deletePost(post.id);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Skill deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final post = controller.allPosts
        .where((p) => p.id == widget.postId)
        .firstOrNull;

    if (post == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Skill Details')),
        body: const Center(child: Text('This skill is no longer available.')),
      );
    }

    final mentor = controller.studentById(post.authorId);
    final comments = controller.commentsFor(post.id);
    final isLiked = controller.isPostLiked(post.id);
    final isBookmarked = controller.isPostBookmarked(post.id);
    final isOwn = controller.isOwnPost(post);
    final followersCount = controller.followersCountFor(mentor);
    final fullStars = post.rating.round().clamp(1, 5);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Details'),
        actions: [
          IconButton(
            tooltip: isBookmarked ? 'Remove bookmark' : 'Save skill',
            onPressed: () => controller.toggleBookmark(post.id),
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? scheme.primary : null,
            ),
          ),
          if (isOwn)
            IconButton(
              tooltip: 'Delete skill',
              onPressed: () => _confirmDelete(controller, post),
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    // Hero image placeholder
                    GradientBanner(
                      accentIndex: post.accentIndex,
                      category: post.category,
                      height: 214,
                      borderRadius: BorderRadius.circular(24),
                      badgeText: post.isFeatured ? 'Featured' : null,
                      heroTag: 'post_banner_${post.id}',
                      bottomWidget: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: Color(0xFFFBBF24),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${post.rating.toStringAsFixed(1)} · ${comments.length} reviews',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            post.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.18,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Rating & stats strip
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        post.rating.toStringAsFixed(1),
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(width: 6),
                                      Row(
                                        children: List.generate(5, (index) {
                                          return Icon(
                                            index < fullStars
                                                ? Icons.star_rounded
                                                : Icons.star_border_rounded,
                                            size: 17,
                                            color: const Color(0xFFD97706),
                                          );
                                        }),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Based on ${comments.length + 12} learner ratings',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => controller.toggleLike(post.id),
                              icon: Icon(
                                isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 18,
                                color: isLiked ? const Color(0xFFEF4444) : null,
                              ),
                              label: Text('${controller.likesCountFor(post)}'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Description section
                    Text(
                      'About this Skill',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.description,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.55,
                              ),
                            ),
                            if (post.projectLink != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer.withValues(
                                    alpha: 0.45,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.link_rounded,
                                      size: 18,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        post.projectLink!,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: scheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (post.tags.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: post.tags.map((tag) {
                                  return Chip(label: Text('#$tag'));
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Mentor Profile section
                    Text(
                      'Mentor Profile',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  TalentProfileScreen(studentId: mentor.id),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  MonogramAvatar(
                                    initials: mentor.initials,
                                    accentIndex: mentor.accentIndex,
                                    radius: 26,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                mentor.name,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                              ),
                                            ),
                                            if (mentor.isVerified) ...[
                                              const SizedBox(width: 4),
                                              Icon(
                                                Icons.verified_rounded,
                                                size: 16,
                                                color: scheme.primary,
                                              ),
                                            ],
                                          ],
                                        ),
                                        Text(
                                          mentor.headline,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: scheme.primary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        Text(
                                          '${mentor.department} · ${mentor.year} · $followersCount followers',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!mentor.isCurrentUser) ...[
                                    const SizedBox(width: 8),
                                    controller.isStudentFollowed(mentor.id)
                                        ? OutlinedButton(
                                            onPressed: () => controller
                                                .toggleFollow(mentor.id),
                                            child: const Text('Following'),
                                          )
                                        : FilledButton(
                                            onPressed: () => controller
                                                .toggleFollow(mentor.id),
                                            child: const Text('Follow'),
                                          ),
                                  ],
                                ],
                              ),
                              if (mentor.bio.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(
                                  mentor.bio,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                              if (mentor.skills.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: mentor.skills.take(4).map((skill) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.secondaryContainer
                                            .withValues(alpha: 0.6),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        skill,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: scheme.onSecondaryContainer,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Learning Options section
                    Text(
                      'Learning Options',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _LearningOptionTile(
                      icon: Icons.swap_horiz_rounded,
                      accentColor: scheme.primary,
                      title: '1-on-1 Skill Swap',
                      subtitle:
                          'Trade a skill you know for hands-on guidance from ${mentor.name.split(' ').first}.',
                      badge: 'Free',
                      actionLabel: 'Request',
                      onTap: () => _requestLearningOption(
                        controller: controller,
                        post: post,
                        mentorId: mentor.id,
                        mentorName: mentor.name,
                        optionLabel: 'Skill Swap',
                        message:
                            'Hi ${mentor.name.split(' ').first}, I would love to swap skills and learn more about ${post.title}!',
                      ),
                    ),
                    const SizedBox(height: 10),
                    _LearningOptionTile(
                      icon: Icons.video_call_rounded,
                      accentColor: scheme.secondary,
                      title: 'Live Peer Session',
                      subtitle:
                          '45-min interactive walkthrough with Q&A and feedback.',
                      badge: '45 min',
                      actionLabel: 'Book',
                      onTap: () => _requestLearningOption(
                        controller: controller,
                        post: post,
                        mentorId: mentor.id,
                        mentorName: mentor.name,
                        optionLabel: 'Live Session',
                        message:
                            'Hi ${mentor.name.split(' ').first}, could we schedule a 45-min live session on ${post.title}?',
                      ),
                    ),
                    const SizedBox(height: 10),
                    _LearningOptionTile(
                      icon: Icons.bookmark_add_outlined,
                      accentColor: scheme.tertiary,
                      title: 'Self-Paced Practice',
                      subtitle: isBookmarked
                          ? 'Saved in your Profile for offline review anytime.'
                          : 'Save this skill card and notes to learn at your own pace.',
                      badge: 'Offline',
                      actionLabel: isBookmarked ? 'Saved' : 'Save',
                      isCompleted: isBookmarked,
                      onTap: () {
                        controller.toggleBookmark(post.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isBookmarked
                                  ? 'Removed from Saved skills'
                                  : 'Saved for self-paced practice!',
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.30),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _openRequestToLearnSheet(
                            controller: controller,
                            post: post,
                            mentor: mentor,
                          ),
                          child: const SizedBox(
                            height: 52,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.school_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Request to Learn',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Reviews & Comments (${comments.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (comments.isEmpty)
                      Text(
                        'Be the first to leave a rating note or question.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      )
                    else
                      ...comments.map(
                        (comment) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MonogramAvatar(
                                    initials: comment.authorInitials,
                                    accentIndex: comment.authorName.hashCode,
                                    radius: 17,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                comment.authorName,
                                                style: theme
                                                    .textTheme
                                                    .labelLarge
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                            Text(
                                              DateFormatter.relativeTime(
                                                comment.createdAt,
                                              ),
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          comment.body,
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                border: Border(
                  top: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _submitComment(controller),
                          decoration: const InputDecoration(
                            hintText: 'Ask a question or write a review...',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Send comment',
                        onPressed: () => _submitComment(controller),
                        icon: const Icon(Icons.send_rounded, size: 20),
                      ),
                    ],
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

class _LearningOptionTile extends StatelessWidget {
  const _LearningOptionTile({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.actionLabel,
    required this.onTap,
    this.isCompleted = false,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final String badge;
  final String actionLabel;
  final VoidCallback onTap;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isCompleted)
                OutlinedButton(
                  onPressed: onTap,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                  ),
                  child: Text(actionLabel),
                )
              else
                FilledButton(
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                  ),
                  child: Text(actionLabel),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
