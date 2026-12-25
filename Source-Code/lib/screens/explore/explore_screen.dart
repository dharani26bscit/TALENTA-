import 'package:material_ui/material_ui.dart';

import '../../data/models/showcase_post.dart';
import '../../data/models/student_profile.dart';
import '../../data/models/talent_category.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/category_chip_bar.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/gradient_banner.dart';
import '../../widgets/monogram_avatar.dart';
import '../../widgets/showcase_card.dart';
import '../../widgets/talent_card.dart';
import '../showcase/showcase_detail_screen.dart';
import 'talent_profile_screen.dart';

enum _ExploreMode { skills, mentors }

enum _SkillSort { newest, topRated, mostLiked }

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  TalentCategory _selectedCategory = TalentCategory.all;
  _ExploreMode _mode = _ExploreMode.skills;
  _SkillSort _sort = _SkillSort.topRated;
  bool _isGridView = true;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ShowcasePost> _filterSkills(TalentaController controller) {
    final normalized = _query.trim().toLowerCase();
    final filtered = controller.allPosts.where((post) {
      if (_selectedCategory != TalentCategory.all &&
          post.category != _selectedCategory) {
        return false;
      }
      if (normalized.isEmpty) return true;
      final mentor = controller.studentById(post.authorId);
      return post.title.toLowerCase().contains(normalized) ||
          post.description.toLowerCase().contains(normalized) ||
          post.category.label.toLowerCase().contains(normalized) ||
          mentor.name.toLowerCase().contains(normalized) ||
          post.tags.any((t) => t.toLowerCase().contains(normalized));
    }).toList();

    switch (_sort) {
      case _SkillSort.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _SkillSort.topRated:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
      case _SkillSort.mostLiked:
        filtered.sort(
          (a, b) => controller
              .likesCountFor(b)
              .compareTo(controller.likesCountFor(a)),
        );
    }

    return filtered;
  }

  List<StudentProfile> _filterMentors(TalentaController controller) {
    final normalized = _query.trim().toLowerCase();
    return controller.students.where((student) {
      if (_selectedCategory != TalentCategory.all &&
          student.primaryCategory != _selectedCategory) {
        return false;
      }
      if (normalized.isEmpty) return true;
      return student.name.toLowerCase().contains(normalized) ||
          student.headline.toLowerCase().contains(normalized) ||
          student.department.toLowerCase().contains(normalized) ||
          student.skills.any((s) => s.toLowerCase().contains(normalized));
    }).toList();
  }

  void _openSkillDetail(ShowcasePost post) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShowcaseDetailScreen(postId: post.id),
      ),
    );
  }

  void _openMentorProfile(String studentId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TalentProfileScreen(studentId: studentId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final skills = _filterSkills(controller);
    final mentors = _filterMentors(controller);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth >= 900 ? 920.0 : 720.0;
            final gridColumns = constraints.maxWidth >= 760 ? 3 : 2;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Explore Skills',
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.6,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${controller.allPosts.length} skills · ${controller.students.length} mentors available',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_mode == _ExploreMode.skills)
                              Container(
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer.withValues(
                                    alpha: 0.45,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.all(3),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _ViewToggleButton(
                                      tooltip: 'Grid view',
                                      icon: Icons.grid_view_rounded,
                                      selected: _isGridView,
                                      onTap: () =>
                                          setState(() => _isGridView = true),
                                    ),
                                    _ViewToggleButton(
                                      tooltip: 'List view',
                                      icon: Icons.view_list_rounded,
                                      selected: !_isGridView,
                                      onTap: () =>
                                          setState(() => _isGridView = false),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: SegmentedButton<_ExploreMode>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: _ExploreMode.skills,
                              icon: const Icon(
                                Icons.auto_awesome_rounded,
                                size: 17,
                              ),
                              label: Text('Skills (${skills.length})'),
                            ),
                            ButtonSegment(
                              value: _ExploreMode.mentors,
                              icon: const Icon(Icons.groups_rounded, size: 17),
                              label: Text('Mentors (${mentors.length})'),
                            ),
                          ],
                          selected: {_mode},
                          onSelectionChanged: (selection) {
                            setState(() => _mode = selection.first);
                          },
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
                            hintText: _mode == _ExploreMode.skills
                                ? 'Search skills, mentors, or categories...'
                                : 'Search mentors by name or skill...',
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
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CategoryChipBar(
                          selected: _selectedCategory,
                          onSelected: (category) {
                            setState(() => _selectedCategory = category);
                          },
                        ),
                      ),
                    ),
                    if (_mode == _ExploreMode.skills) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Row(
                            children: [
                              Text(
                                '${skills.length} ${skills.length == 1 ? 'skill' : 'skills'}',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              PopupMenuButton<_SkillSort>(
                                tooltip: 'Sort skills',
                                initialValue: _sort,
                                onSelected: (value) =>
                                    setState(() => _sort = value),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: _SkillSort.topRated,
                                    child: Text('Top Rated'),
                                  ),
                                  PopupMenuItem(
                                    value: _SkillSort.newest,
                                    child: Text('Newest'),
                                  ),
                                  PopupMenuItem(
                                    value: _SkillSort.mostLiked,
                                    child: Text('Most Liked'),
                                  ),
                                ],
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest
                                        .withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.sort_rounded,
                                        size: 16,
                                        color: scheme.primary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        switch (_sort) {
                                          _SkillSort.topRated => 'Top Rated',
                                          _SkillSort.newest => 'Newest',
                                          _SkillSort.mostLiked => 'Most Liked',
                                        },
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: scheme.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (skills.isEmpty)
                        const SliverToBoxAdapter(
                          child: EmptyStateView(
                            icon: Icons.search_off_rounded,
                            title: 'No matching skills',
                            message:
                                'Try another keyword or reset the category filter to All.',
                          ),
                        )
                      else if (_isGridView)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
                          sliver: SliverGrid.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: gridColumns,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  mainAxisExtent: 266,
                                ),
                            itemCount: skills.length,
                            itemBuilder: (context, index) {
                              final post = skills[index];
                              final mentor = controller.studentById(
                                post.authorId,
                              );
                              return _CompactSkillGridCard(
                                post: post,
                                mentor: mentor,
                                isBookmarked: controller.isPostBookmarked(
                                  post.id,
                                ),
                                onTap: () => _openSkillDetail(post),
                                onMentorTap: () => _openMentorProfile(mentor.id),
                                onBookmark: () =>
                                    controller.toggleBookmark(post.id),
                              );
                            },
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
                          sliver: SliverList.separated(
                            itemCount: skills.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 14),
                            itemBuilder: (context, index) {
                              final post = skills[index];
                              final mentor = controller.studentById(
                                post.authorId,
                              );
                              return ShowcaseCard(
                                post: post,
                                author: mentor,
                                isLiked: controller.isPostLiked(post.id),
                                isBookmarked: controller.isPostBookmarked(
                                  post.id,
                                ),
                                likesCount: controller.likesCountFor(post),
                                commentsCount: controller
                                    .commentsFor(post.id)
                                    .length,
                                onTap: () => _openSkillDetail(post),
                                onAuthorTap: () =>
                                    _openMentorProfile(mentor.id),
                                onLike: () => controller.toggleLike(post.id),
                                onBookmark: () =>
                                    controller.toggleBookmark(post.id),
                              );
                            },
                          ),
                        ),
                    ] else if (mentors.isEmpty)
                      const SliverToBoxAdapter(
                        child: EmptyStateView(
                          icon: Icons.people_outline_rounded,
                          title: 'No matching mentors',
                          message:
                              'Try a broader skill keyword or switch back to All.',
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
                        sliver: SliverList.separated(
                          itemCount: mentors.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final student = mentors[index];
                            return TalentCard(
                              student: student,
                              followersCount: controller.followersCountFor(
                                student,
                              ),
                              showcasesCount: controller
                                  .postsByAuthor(student.id)
                                  .length,
                              isFollowing: controller.isStudentFollowed(
                                student.id,
                              ),
                              onTap: () => _openMentorProfile(student.id),
                              onToggleFollow: () =>
                                  controller.toggleFollow(student.id),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ViewToggleButton extends StatelessWidget {
  const _ViewToggleButton({
    required this.tooltip,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: selected ? scheme.primary : Colors.transparent,
        foregroundColor: selected ? Colors.white : scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
      icon: Icon(icon, size: 19),
    );
  }
}

class _CompactSkillGridCard extends StatelessWidget {
  const _CompactSkillGridCard({
    required this.post,
    required this.mentor,
    required this.isBookmarked,
    required this.onTap,
    required this.onMentorTap,
    required this.onBookmark,
  });

  final ShowcasePost post;
  final StudentProfile mentor;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onMentorTap;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientBanner(
                accentIndex: post.accentIndex,
                category: post.category,
                height: 110,
                borderRadius: BorderRadius.circular(16),
                bottomWidget: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.30),
                        borderRadius: BorderRadius.circular(999),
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
                    Material(
                      color: Colors.black.withValues(alpha: 0.28),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onBookmark,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                post.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.22,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: onMentorTap,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      MonogramAvatar(
                        initials: mentor.initials,
                        accentIndex: mentor.accentIndex,
                        radius: 13,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mentor.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                            Text(
                              'Mentor',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 10,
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
            ],
          ),
        ),
      ),
    );
  }
}
