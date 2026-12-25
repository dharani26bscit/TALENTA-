import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/event_card.dart';
import '../../widgets/monogram_avatar.dart';
import '../../widgets/showcase_card.dart';
import '../dashboard/dashboard_screen.dart';
import '../events/event_detail_screen.dart';
import '../explore/talent_profile_screen.dart';
import '../showcase/create_showcase_screen.dart';
import '../showcase/showcase_detail_screen.dart';
import 'edit_profile_sheet.dart';
import 'saved_skills_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedTab = 0;

  void _openEditProfile() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const EditProfileSheet(),
    );
  }

  Future<void> _confirmReset(TalentaController controller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This restores the default profile, skill opportunities, comments, requests, and event registrations.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await controller.resetDemoData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo data restored')),
      );
    }
  }

  Future<void> _confirmLogout(TalentaController controller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your skill offers, requests, saved items, and registered events stay saved locally on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      controller.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final user = controller.currentUser;
    final myPosts = controller.myPosts;
    final savedPosts = controller.bookmarkedPosts;
    final joinedEvents = controller.registeredEvents;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final gradient = AppColors.gradientAt(user.accentIndex);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'My Profile',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit profile',
                          onPressed: _openEditProfile,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'Sign out',
                          onPressed: () => _confirmLogout(controller),
                          icon: const Icon(Icons.logout_rounded),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Settings',
                          icon: const Icon(Icons.more_vert_rounded),
                          onSelected: (value) {
                            switch (value) {
                              case 'system':
                                controller.setThemeMode(ThemeMode.system);
                              case 'light':
                                controller.setThemeMode(ThemeMode.light);
                              case 'dark':
                                controller.setThemeMode(ThemeMode.dark);
                              case 'dashboard':
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const DashboardScreen(),
                                  ),
                                );
                              case 'saved':
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const SavedSkillsScreen(),
                                  ),
                                );
                              case 'reset':
                                _confirmReset(controller);
                              case 'logout':
                                _confirmLogout(controller);
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'system',
                              child: Text('Theme: System'),
                            ),
                            const PopupMenuItem(
                              value: 'light',
                              child: Text('Theme: Light'),
                            ),
                            const PopupMenuItem(
                              value: 'dark',
                              child: Text('Theme: Dark'),
                            ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'dashboard',
                              child: Text('Dashboard'),
                            ),
                            const PopupMenuItem(
                              value: 'saved',
                              child: Text('Saved skills'),
                            ),
                            const PopupMenuItem(
                              value: 'reset',
                              child: Text('Reset demo data'),
                            ),
                            const PopupMenuItem(
                              value: 'logout',
                              child: Text('Sign out'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 92,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: gradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: -20,
                                  top: -26,
                                  child: Container(
                                    width: 112,
                                    height: 112,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(
                                        alpha: 0.16,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 24,
                                  bottom: -36,
                                  child: Container(
                                    width: 84,
                                    height: 84,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(
                                        alpha: 0.10,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Transform.translate(
                                  offset: const Offset(0, -28),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () {
                                          controller
                                              .cycleCurrentUserAvatarTheme();
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Profile photo placeholder style updated',
                                              ),
                                              duration: Duration(seconds: 2),
                                            ),
                                          );
                                        },
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            MonogramAvatar(
                                              initials: user.initials,
                                              accentIndex: user.accentIndex,
                                              radius: 32,
                                              showBorder: true,
                                            ),
                                            Positioned(
                                              right: 0,
                                              bottom: 0,
                                              child: Container(
                                                width: 24,
                                                height: 24,
                                                decoration: BoxDecoration(
                                                  color: scheme.primary,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: scheme.surface,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: const Icon(
                                                  Icons.camera_alt_rounded,
                                                  size: 12,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              top: 32,
                                            ),
                                            child: OutlinedButton.icon(
                                              onPressed: _openEditProfile,
                                              style: OutlinedButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 10,
                                                    ),
                                              ),
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 16,
                                              ),
                                              label: const Text(
                                                'Edit Profile',
                                                overflow: TextOverflow.ellipsis,
                                              ),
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
                                        user.name,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.4,
                                            ),
                                      ),
                                    ),
                                    if (user.isVerified) ...[
                                      const SizedBox(width: 6),
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 19,
                                        color: scheme.primary,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user.headline,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${user.department} · ${user.year}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                if (controller.activeEmail != null) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer.withValues(
                                        alpha: 0.5,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.mail_outline_rounded,
                                          size: 13,
                                          color: scheme.primary,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          controller.activeEmail!,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: scheme.primary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Text(
                                  user.bio,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 16,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Skills Offered',
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (user.skills.isEmpty)
                                  Text(
                                    'Add skills you can teach in Edit Profile.',
                                    style: theme.textTheme.bodySmall,
                                  )
                                else
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: user.skills.map((skill) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: scheme.primaryContainer
                                              .withValues(alpha: 0.65),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          skill,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: scheme.primary,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.school_rounded,
                                      size: 16,
                                      color: scheme.secondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Skills Learning',
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (user.learningSkills.isEmpty)
                                  Text(
                                    'Add skills you want to learn in Edit Profile.',
                                    style: theme.textTheme.bodySmall,
                                  )
                                else
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: user.learningSkills.map((skill) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: scheme.secondaryContainer
                                              .withValues(alpha: 0.65),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          skill,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: scheme.secondary,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    _MetricTile(
                                      value: '${myPosts.length}',
                                      label: 'Posts',
                                    ),
                                    const SizedBox(width: 8),
                                    _MetricTile(
                                      value: '${controller.totalMyLikes}',
                                      label: 'Likes',
                                    ),
                                    const SizedBox(width: 8),
                                    _MetricTile(
                                      value: '${savedPosts.length}',
                                      label: 'Saved',
                                    ),
                                    const SizedBox(width: 8),
                                    _MetricTile(
                                      value: '${joinedEvents.length}',
                                      label: 'Events',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.palette_outlined,
                              size: 20,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Appearance',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            SegmentedButton<ThemeMode>(
                              showSelectedIcon: false,
                              style: const ButtonStyle(
                                visualDensity: VisualDensity.compact,
                              ),
                              segments: const [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text('Auto'),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text('Light'),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text('Dark'),
                                ),
                              ],
                              selected: {controller.themeMode},
                              onSelectionChanged: (selection) {
                                controller.setThemeMode(selection.first);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                    child: SegmentedButton<int>(
                      segments: [
                        ButtonSegment(
                          value: 0,
                          label: Text('Mine (${myPosts.length})'),
                        ),
                        ButtonSegment(
                          value: 1,
                          label: Text('Saved (${savedPosts.length})'),
                        ),
                        ButtonSegment(
                          value: 2,
                          label: Text('Events (${joinedEvents.length})'),
                        ),
                      ],
                      selected: {_selectedTab},
                      onSelectionChanged: (selection) {
                        setState(() => _selectedTab = selection.first);
                      },
                    ),
                  ),
                ),
                ..._buildTabSlivers(context, controller),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTabSlivers(
    BuildContext context,
    TalentaController controller,
  ) {
    if (_selectedTab == 0) {
      final posts = controller.myPosts;
      if (posts.isEmpty) {
        return [
          SliverToBoxAdapter(
            child: EmptyStateView(
              icon: Icons.rocket_launch_outlined,
              title: 'Offer your first skill',
              message:
                  'Post a skill-sharing opportunity so community members can discover it and send requests.',
              actionLabel: 'Offer a Skill',
              onAction: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CreateShowcaseScreen(),
                  ),
                );
              },
            ),
          ),
        ];
      }
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
          sliver: SliverList.separated(
            itemCount: posts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final post = posts[index];
              final author = controller.studentById(post.authorId);
              return ShowcaseCard(
                post: post,
                author: author,
                isLiked: controller.isPostLiked(post.id),
                isBookmarked: controller.isPostBookmarked(post.id),
                likesCount: controller.likesCountFor(post),
                commentsCount: controller.commentsFor(post.id).length,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ShowcaseDetailScreen(postId: post.id),
                    ),
                  );
                },
                onAuthorTap: () {},
                onLike: () => controller.toggleLike(post.id),
                onBookmark: () => controller.toggleBookmark(post.id),
              );
            },
          ),
        ),
      ];
    }

    if (_selectedTab == 1) {
      final posts = controller.bookmarkedPosts;
      if (posts.isEmpty) {
        return const [
          SliverToBoxAdapter(
            child: EmptyStateView(
              icon: Icons.bookmark_border_rounded,
              title: 'No saved skills yet',
              message:
                  'Favorite skill-sharing opportunities to keep them handy here.',
            ),
          ),
        ];
      }
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
          sliver: SliverList.separated(
            itemCount: posts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final post = posts[index];
              final author = controller.studentById(post.authorId);
              return ShowcaseCard(
                post: post,
                author: author,
                isLiked: controller.isPostLiked(post.id),
                isBookmarked: controller.isPostBookmarked(post.id),
                likesCount: controller.likesCountFor(post),
                commentsCount: controller.commentsFor(post.id).length,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ShowcaseDetailScreen(postId: post.id),
                    ),
                  );
                },
                onAuthorTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TalentProfileScreen(studentId: author.id),
                    ),
                  );
                },
                onLike: () => controller.toggleLike(post.id),
                onBookmark: () => controller.toggleBookmark(post.id),
              );
            },
          ),
        ),
      ];
    }

    final events = controller.registeredEvents;
    if (events.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: EmptyStateView(
            icon: Icons.event_outlined,
            title: 'No registered events',
            message:
                'Join community sessions, workshops, and meetups from the Events screen.',
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
        sliver: SliverList.separated(
          itemCount: events.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final event = events[index];
            return EventCard(
              event: event,
              registeredCount: controller.registeredCountFor(event),
              isRegistered: true,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EventDetailScreen(eventId: event.id),
                  ),
                );
              },
              onToggleRegister: () =>
                  controller.toggleEventRegistration(event.id),
            );
          },
        ),
      ),
    ];
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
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
