import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/showcase_post.dart';
import '../../data/models/talent_category.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/category_chip_bar.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/gradient_banner.dart';
import '../../widgets/monogram_avatar.dart';
import '../../widgets/showcase_card.dart';
import '../dashboard/dashboard_screen.dart';
import '../events/events_screen.dart';
import '../explore/talent_profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/saved_skills_screen.dart';
import 'create_showcase_screen.dart';
import 'showcase_detail_screen.dart';

class ShowcaseFeedScreen extends StatefulWidget {
  const ShowcaseFeedScreen({super.key, this.onNavigateTab});

  final ValueChanged<int>? onNavigateTab;

  @override
  State<ShowcaseFeedScreen> createState() => _ShowcaseFeedScreenState();
}

class _ShowcaseFeedScreenState extends State<ShowcaseFeedScreen> {
  final TextEditingController _searchController = TextEditingController();
  TalentCategory _selectedCategory = TalentCategory.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ShowcasePost> _filterPosts(TalentaController controller) {
    return controller.allPosts.where((post) {
      if (_selectedCategory != TalentCategory.all &&
          post.category != _selectedCategory) {
        return false;
      }
      return controller.matchesSkillSearch(post, _query);
    }).toList();
  }

  void _openPost(ShowcasePost post) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShowcaseDetailScreen(postId: post.id),
      ),
    );
  }

  void _openAuthor(String authorId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TalentProfileScreen(studentId: authorId),
      ),
    );
  }

  void _openCreate() {
    if (widget.onNavigateTab != null) {
      widget.onNavigateTab!(2);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CreateShowcaseScreen(),
      ),
    );
  }

  void _openEvents() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const EventsScreen(showBackButton: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filtered = _filterPosts(controller);
    final featured = controller.featuredPosts;
    final showSpotlight =
        _query.trim().isEmpty &&
        _selectedCategory == TalentCategory.all &&
        featured.isNotEmpty;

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
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            gradient: LinearGradient(
                              colors: [scheme.primary, scheme.secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: scheme.primary.withValues(alpha: 0.28),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Talenta',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              Text(
                                'Skill-sharing opportunities & requests',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Notifications',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const NotificationsScreen(),
                              ),
                            );
                          },
                          icon: controller.unreadNotificationsCount > 0
                              ? Badge.count(
                                  count: controller.unreadNotificationsCount,
                                  child: const Icon(
                                    Icons.notifications_outlined,
                                  ),
                                )
                              : const Icon(Icons.notifications_outlined),
                        ),
                        IconButton(
                          tooltip: 'Saved skills',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SavedSkillsScreen(
                                  onExploreSkills: () =>
                                      widget.onNavigateTab?.call(1),
                                ),
                              ),
                            );
                          },
                          icon: controller.bookmarkedPosts.isNotEmpty
                              ? Badge.count(
                                  count: controller.bookmarkedPosts.length,
                                  child: const Icon(
                                    Icons.bookmark_border_rounded,
                                  ),
                                )
                              : const Icon(Icons.bookmark_border_rounded),
                        ),
                        IconButton(
                          tooltip: controller.themeMode == ThemeMode.dark
                              ? 'Switch to light mode'
                              : 'Switch to dark mode',
                          onPressed: () {
                            final isDark =
                                Theme.of(context).brightness == Brightness.dark;
                            controller.setThemeMode(
                              isDark ? ThemeMode.light : ThemeMode.dark,
                            );
                          },
                          icon: Icon(
                            Theme.of(context).brightness == Brightness.dark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.24),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -24,
                            top: -28,
                            child: Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Welcome back, ${controller.currentUser.name.split(' ').first} 👋',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                  Material(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(999),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(999),
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const DashboardScreen(),
                                          ),
                                        );
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.dashboard_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Dashboard',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Post opportunities, connect with participants, and track every request.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  _HeroStatChip(
                                    label: 'Skills',
                                    value: '${controller.allPosts.length}',
                                    onTap: () => widget.onNavigateTab?.call(0),
                                  ),
                                  const SizedBox(width: 8),
                                  _HeroStatChip(
                                    label: 'Creators',
                                    value: '${controller.students.length}',
                                    onTap: () => widget.onNavigateTab?.call(1),
                                  ),
                                  const SizedBox(width: 8),
                                  _HeroStatChip(
                                    label: 'Events',
                                    value: '${controller.events.length}',
                                    onTap: _openEvents,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: 'Search skills, categories, or mentors...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Skill Categories',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (_selectedCategory != TalentCategory.all)
                          TextButton(
                            onPressed: () {
                              setState(
                                () => _selectedCategory = TalentCategory.all,
                              );
                            },
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            child: const Text('Reset'),
                          )
                        else
                          Text(
                            '${TalentCategory.selectable.length} skills',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: CategoryChipBar(
                      selected: _selectedCategory,
                      onSelected: (category) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                  ),
                ),
                if (showSpotlight) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Featured Skills',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 18,
                            color: scheme.secondary,
                          ),
                          const SizedBox(width: 8),
                          const Spacer(),
                          Text(
                            '${featured.length} picks',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 162,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: featured.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final post = featured[index];
                          final author = controller.studentById(post.authorId);
                          return SizedBox(
                            width: 276,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => _openPost(post),
                              child: GradientBanner(
                                accentIndex: post.accentIndex,
                                category: post.category,
                                height: 162,
                                borderRadius: BorderRadius.circular(20),
                                badgeText: 'Featured',
                                bottomWidget: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      post.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        MonogramAvatar(
                                          initials: author.initials,
                                          accentIndex: author.accentIndex,
                                          radius: 12,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            author.name,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.92,
                                              ),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(
                                              alpha: 0.28,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.star_rounded,
                                                size: 13,
                                                color: Color(0xFFFBBF24),
                                              ),
                                              const SizedBox(width: 2),
                                              Text(
                                                post.rating.toStringAsFixed(1),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                    child: Row(
                      children: [
                        Text(
                          _selectedCategory == TalentCategory.all
                              ? 'Latest Opportunities'
                              : '${_selectedCategory.label} Opportunities',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${filtered.length} ${filtered.length == 1 ? 'post' : 'posts'}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'No opportunities match yet',
                      message:
                          'Try clearing your search filter or post the first skill-sharing opportunity in this category.',
                      actionLabel: 'Offer a Skill',
                      onAction: _openCreate,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 124),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final post = filtered[index];
                        final author = controller.studentById(post.authorId);
                        return ShowcaseCard(
                          post: post,
                          author: author,
                          enableHero: true,
                          isLiked: controller.isPostLiked(post.id),
                          isBookmarked: controller.isPostBookmarked(post.id),
                          likesCount: controller.likesCountFor(post),
                          commentsCount: controller.commentsFor(post.id).length,
                          onTap: () => _openPost(post),
                          onAuthorTap: () => _openAuthor(author.id),
                          onLike: () => controller.toggleLike(post.id),
                          onBookmark: () {
                            final wasSaved = controller.isPostBookmarked(
                              post.id,
                            );
                            controller.toggleBookmark(post.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  wasSaved
                                      ? 'Removed from Saved'
                                      : 'Saved to your profile',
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

class _HeroStatChip extends StatelessWidget {
  const _HeroStatChip({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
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
