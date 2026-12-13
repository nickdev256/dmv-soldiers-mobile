
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';

import '../widgets/dashboard_header.dart';
import '../widgets/home_hero.dart';
import '../widgets/next_game_card.dart';
import '../widgets/latest_news.dart';
import '../widgets/highlights_section.dart';
import '../widgets/team_shortcuts.dart';
import '../widgets/sponsors_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be available soon.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DashboardHeader(),

                    const SizedBox(height: 22),

                    HomeHero(),

                    const SizedBox(height: 26),

                    NextGameCard(),

                    const SizedBox(height: 28),

                    LatestNews(),

                    const SizedBox(height: 28),

                    HighlightsSection(),

                    const SizedBox(height: 28),

                    TeamShortcuts(),

                    const SizedBox(height: 28),

                    SponsorsSection(),

                    const SizedBox(height: 24),

                    _buildCommunitySection(context),

                    const SizedBox(height: 24),

                    _buildAskCoachSection(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  Widget _buildCommunitySection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.volunteer_activism_outlined,
              color: AppColors.primary,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Beyond the Game',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Discover our community activities and initiatives.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showComingSoon(
              context,
              'Community activities',
            ),
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildAskCoachSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.question_answer_outlined,
            color: Colors.white,
            size: 28,
          ),
          const SizedBox(height: 12),
          const Text(
            'Ask the Coach',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Have a question for the team? Send it to our coaching staff.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => _showComingSoon(context, 'Ask the Coach'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white),
            ),
            child: const Text('Send a Question'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    return NavigationBar(
      selectedIndex: 0,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.primary.withOpacity(0.12),
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            break;
          case 1:
            _showComingSoon(context, 'Games');
            break;
          case 2:
            _showComingSoon(context, 'News');
            break;
          case 3:
            context.go(Routes.roster);
            break;
          case 4:
            _showComingSoon(context, 'Profile');
            break;
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined),
          label: 'Games',
        ),
        NavigationDestination(
          icon: Icon(Icons.article_outlined),
          label: 'News',
        ),
        NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          label: 'Team',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    );
  }
}
