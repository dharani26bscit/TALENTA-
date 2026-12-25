import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../data/models/showcase_post.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/gradient_banner.dart';
import '../../widgets/monogram_avatar.dart';
import '../explore/talent_profile_screen.dart';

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

  Future<void> _confirmDelete(
    TalentaController controller,
    ShowcasePost post,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete showcase?'),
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
        const SnackBar(content: Text('Showcase deleted')),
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
        appBar: AppBar(title: const Text('Showcase')),
        body: const Center(child: Text('This showcase is no longer available.')),
      );
    }

    final author = controller.studentById(post.authorId);
    final comments = controller.commentsFor(post.id);
    final isLiked = controller.isPostLiked(post.id);
    final isBookmarked = controller.isPostBookmarked(post.id);
    final isOwn = controller.isOwnPost(post);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Showcase'),
        actions: [
          IconButton(
            tooltip: isBookmarked ? 'Remove bookmark' : 'Save showcase',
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
              tooltip: 'Delete showcase',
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
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    GradientBanner(
                      accentIndex: post.accentIndex,
                      category: post.category,
                      height: 210,
                      borderRadius: BorderRadius.circular(24),
                      badgeText: post.isFeatured ? 'Featured' : null,
                      heroTag: 'post_banner_${post.id}',
                      bottomWidget: Text(
                        post.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.18,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  TalentProfileScreen(studentId: author.id),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              MonogramAvatar(
                                initials: author.initials,
                                accentIndex: author.accentIndex,
                                radius: 22,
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
                                            author.name,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        if (author.isVerified) ...[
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
                                      '${author.department} · ${author.year}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!author.isCurrentUser)
                                controller.isStudentFollowed(author.id)
                                    ? OutlinedButton(
                                        onPressed: () =>
                                            controller.toggleFollow(author.id),
                                        child: const Text('Following'),
                                      )
                                    : FilledButton(
                                        onPressed: () =>
                                            controller.toggleFollow(author.id),
                                        child: const Text('Follow'),
                                      ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      post.description,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                    ),
                    if (post.projectLink != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.55,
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
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                post.projectLink!,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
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
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () => controller.toggleLike(post.id),
                          icon: Icon(
                            isLiked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isLiked ? const Color(0xFFEF4444) : null,
                          ),
                          label: Text(
                            '${controller.likesCountFor(post)} Appreciate',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Posted ${DateFormatter.relativeTime(post.createdAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Comments (${comments.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (comments.isEmpty)
                      Text(
                        'Be the first to share feedback or encouragement.',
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
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        scheme.onSurfaceVariant,
                                                  ),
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
                            hintText: 'Write an encouraging comment...',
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
