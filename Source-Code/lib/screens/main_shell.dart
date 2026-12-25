import 'package:material_ui/material_ui.dart';

import '../state/talenta_controller.dart';
import 'explore/explore_screen.dart';
import 'profile/profile_screen.dart';
import 'requests/requests_screen.dart';
import 'showcase/create_showcase_screen.dart';
import 'showcase/showcase_feed_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final pendingCount = controller.pendingIncomingRequestsCount;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screens = [
      ShowcaseFeedScreen(onNavigateTab: _selectTab),
      const ExploreScreen(),
      CreateShowcaseScreen(
        isEmbeddedTab: true,
        onPublished: () => _selectTab(0),
        onRequestSent: () => _selectTab(3),
      ),
      const RequestsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(
                      alpha: isDark ? 0.55 : 0.75,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E1B4B).withValues(
                        alpha: isDark ? 0.42 : 0.12,
                      ),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: NavigationBar(
                    selectedIndex: _currentIndex,
                    onDestinationSelected: _selectTab,
                    backgroundColor: Colors.transparent,
                    height: 70,
                    labelBehavior:
                        NavigationDestinationLabelBehavior.alwaysShow,
                    destinations: [
                      const NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.explore_outlined),
                        selectedIcon: Icon(Icons.explore_rounded),
                        label: 'Explore',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.add_box_outlined),
                        selectedIcon: Icon(Icons.add_box_rounded),
                        label: 'Create',
                      ),
                      NavigationDestination(
                        icon: pendingCount > 0
                            ? Badge.count(
                                count: pendingCount,
                                child: const Icon(Icons.inbox_outlined),
                              )
                            : const Icon(Icons.inbox_outlined),
                        selectedIcon: pendingCount > 0
                            ? Badge.count(
                                count: pendingCount,
                                child: const Icon(Icons.inbox_rounded),
                              )
                            : const Icon(Icons.inbox_rounded),
                        label: 'Requests',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded),
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
