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

enum _SkillSort { topRated, newest, mostLiked, aToZ }

enum _MentorSort { mostFollowed, mostSkills, aToZ }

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
  _MentorSort _mentorSort = _MentorSort.mostFollowed;
  bool _isGridView = true;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ShowcasePost> _filterSkills(TalentaController controller) {
    final filtered = controller.allPosts.where((post) {
      if (_selectedCategory != TalentCategory.all &&
          post.category != _selectedCategory) {
        return false;
      }
      return controller.matchesSkillSearch(post, _query);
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
      case _SkillSort.aToZ:
        filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }

    return filtered;
  }

  List<StudentProfile> _filterMentors(TalentaController controller) {
    final filtered = controller.students.where((student) {
      if (_selectedCategory != TalentCategory.all &&
          student.primaryCategory != _selectedCategory) {
        return false;
      }
      return controller.matchesMentorSearch(student, _query);
    }).toList();

    switch (_mentorSort) {
      case _MentorSort.mostFollowed:
        filtered.sort(
          (a, b) => controller
              .followersCountFor(b)
              .compareTo(controller.followersCountFor(a)),
        );
      case _MentorSort.mostSkills:
        filtered.sort(
          (a, b) => controller
              .postsByAuthor(b.id)
              .length
              .compareTo(controller.postsByAuthor(a.id).length),
        );
      case _MentorSort.aToZ:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }

    return filtered;
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = TalentCategory.all;
    });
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
                                ? 'Search skills, categories, or mentors...'
                                : 'Search mentors, skills, or categories...',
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
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                        child: Row(
                          children: [
                            Text(
                              'Filter by Category',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            if (_selectedCategory != TalentCategory.all)
                              TextButton(
                                onPressed: () {
                                  setState(
                                    () =>
                                        _selectedCategory = TalentCategory.all,
                                  );
                                },
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                child: const Text('Reset'),
                              ),
                          ],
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
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.sort_rounded,
                                size: 16,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Sort By',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              if (_query.isNotEmpty ||
                                  _selectedCategory != TalentCategory.all)
                                TextButton(
                                  onPressed: _clearFilters,
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  child: const Text('Clear all'),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SizedBox(
                            height: 40,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              children: [
                                _SortChip(
                                  label: 'Top Rated',
                                  icon: Icons.star_rounded,
                                  selected: _sort == _SkillSort.topRated,
                                  onTap: () => setState(
                                    () => _sort = _SkillSort.topRated,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _SortChip(
                                  label: 'Newest',
                                  icon: Icons.schedule_rounded,
                                  selected: _sort == _SkillSort.newest,
                                  onTap: () => setState(
                                    () => _sort = _SkillSort.newest,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _SortChip(
                                  label: 'Most Liked',
                                  icon: Icons.favorite_rounded,
                                  selected: _sort == _SkillSort.mostLiked,
                                  onTap: () => setState(
                                    () => _sort = _SkillSort.mostLiked,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _SortChip(
                                  label: 'A–Z',
                                  icon: Icons.sort_by_alpha_rounded,
                                  selected: _sort == _SkillSort.aToZ,
                                  onTap: () =>
                                      setState(() => _sort = _SkillSort.aToZ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                          child: Text(
                            _selectedCategory == TalentCategory.all
                                ? 'Showing ${skills.length} ${skills.length == 1 ? 'skill' : 'skills'}'
                                : 'Showing ${skills.length} ${skills.length == 1 ? 'skill' : 'skills'} in ${_selectedCategory.label}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      if (skills.isEmpty)
                        SliverToBoxAdapter(
                          child: EmptyStateView(
                            icon: Icons.search_off_rounded,
                            title: 'No matching skills',
                            message:
                                'Try another keyword or reset the category filter to All.',
                            actionLabel: 'Clear Filters',
                            onAction: _clearFilters,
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
                    ] else ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.sort_rounded,
                                size: 16,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Sort Mentors',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              if (_query.isNotEmpty ||
                                  _selectedCategory != TalentCategory.all)
                                TextButton(
                                  onPressed: _clearFilters,
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  child: const Text('Clear all'),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SizedBox(
                            height: 40,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              children: [
                                _SortChip(
                                  label: 'Most Followed',
                                  icon: Icons.trending_up_rounded,
                                  selected:
                                      _mentorSort == _MentorSort.mostFollowed,
                                  onTap: () => setState(
                                    () =>
                                        _mentorSort = _MentorSort.mostFollowed,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _SortChip(
                                  label: 'Most Skills',
                                  icon: Icons.auto_awesome_rounded,
                                  selected:
                                      _mentorSort == _MentorSort.mostSkills,
                                  onTap: () => setState(
                                    () => _mentorSort = _MentorSort.mostSkills,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _SortChip(
                                  label: 'A–Z',
                                  icon: Icons.sort_by_alpha_rounded,
                                  selected: _mentorSort == _MentorSort.aToZ,
                                  onTap: () => setState(
                                    () => _mentorSort = _MentorSort.aToZ,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (mentors.isEmpty)
                        SliverToBoxAdapter(
                          child: EmptyStateView(
                            icon: Icons.people_outline_rounded,
                            title: 'No matching mentors',
                            message:
                                'Try a broader skill keyword or switch back to All.',
                            actionLabel: 'Clear Filters',
                            onAction: _clearFilters,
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

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FilterChip(
      selected: selected,
      showCheckmark: false,
      avatar: Icon(
        icon,
        size: 15,
        color: selected ? scheme.primary : scheme.onSurfaceVariant,
      ),
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? scheme.primary : scheme.onSurfaceVariant,
      ),
      selectedColor: scheme.primaryContainer,
      backgroundColor: scheme.surfaceContainerLowest,
      side: BorderSide(
        color: selected
            ? scheme.primary.withValues(alpha: 0.45)
            : scheme.outlineVariant.withValues(alpha: 0.8),
      ),
      onSelected: (_) => onTap(),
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
                      color: isBookmarked
                          ? const Color(0xFFEF4444).withValues(alpha: 0.9)
                          : Colors.black.withValues(alpha: 0.30),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onBookmark,
                        child: Tooltip(
                          message: isBookmarked
                              ? 'Remove from favorites'
                              : 'Save to favorites',
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              isBookmarked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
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
