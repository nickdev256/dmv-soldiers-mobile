import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// The frame around the five main tabs. The tab bar stays on screen while
/// you move between Home, Games, News, Team and Profile, and each tab keeps
/// its own scroll position.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    HapticFeedback.selectionClick();
    // Tapping the tab you're already on takes you back to its top page.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  static const _tabCount = 5;

  @override
  Widget build(BuildContext context) {
    final barTheme = Theme.of(context).navigationBarTheme;
    final index = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: ColoredBox(
        color: barTheme.backgroundColor ?? Colors.transparent,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: barTheme.height ?? 66,
            child: Stack(
              children: [
                // The highlight behind the selected tab. It slides across
                // to whichever tab is tapped.
                AnimatedAlign(
                  alignment: Alignment(-1 + index * 2 / (_tabCount - 1), 0),
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  child: FractionallySizedBox(
                    widthFactor: 1 / _tabCount,
                    heightFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ),
                _tabBar(index),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabBar(int index) {
    return NavigationBar(
      backgroundColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      selectedIndex: index,
      onDestinationSelected: _onTap,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.sports_basketball_outlined),
          selectedIcon: Icon(Icons.sports_basketball),
          label: 'Games',
        ),
        NavigationDestination(
          icon: Icon(Icons.article_outlined),
          selectedIcon: Icon(Icons.article),
          label: 'News',
        ),
        NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          selectedIcon: Icon(Icons.groups),
          label: 'Team',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
    );
  }
}
