import 'package:material_ui/material_ui.dart';

import '../../state/talenta_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/showcase_card.dart';
import '../explore/talent_profile_screen.dart';
import '../showcase/showcase_detail_screen.dart';

class SavedSkillsScreen extends StatelessWidget {
  const SavedSkillsScreen({super.key, this.onExploreSkills});

  final VoidCallback? onExploreSkills;

  Future<void> _confirmClearAll(
    BuildContext context,
    TalentaController controller,
    int count,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all saved skills?'),
        content: Text('Remove all $count saved skills from your favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      for (final post in List.of(controller.bookmarkedPosts)) {
        controller.toggleBookmark(post.id);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cleared all saved skills')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final saved = controller.bookmarkedPosts;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          saved.isEmpty ? 'Saved Skills' : 'Saved Skills (${saved.length})',
        ),
        actions: [
          if (saved.isNotEmpty)
            TextButton(
              onPressed: () =>
                  _confirmClearAll(context, controller, saved.length),
              child: Text(
                'Clear all',
                style: TextStyle(color: scheme.error),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: saved.isEmpty
              ? EmptyStateView(
                  icon: Icons.favorite_border_rounded,
                  title: 'No saved skills yet',
                  message:
                      'Tap the favorite button on any skill card to save it here for quick access.',
                  actionLabel: 'Explore Skills',
                  onAction: () {
                    Navigator.of(context).pop();
                    onExploreSkills?.call();
                  },
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                  itemCount: saved.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final post = saved[index];
                    final mentor = controller.studentById(post.authorId);
                    return ShowcaseCard(
                      post: post,
                      author: mentor,
                      isLiked: controller.isPostLiked(post.id),
                      isBookmarked: true,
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
                      onAuthorTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                TalentProfileScreen(studentId: mentor.id),
                          ),
                        );
                      },
                      onLike: () => controller.toggleLike(post.id),
                      onBookmark: () {
                        controller.toggleBookmark(post.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Removed "${post.title}" from Saved Skills',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}
