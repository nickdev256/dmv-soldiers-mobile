import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';

import '../widgets/dashboard_header.dart';
import '../widgets/home_hero.dart';
import '../widgets/next_game_card.dart';
import '../widgets/latest_news.dart';
import '../widgets/highlights_section.dart';
import '../widgets/sponsors_section.dart';
import '../widgets/home_skeleton.dart';
import '../../../shared/widgets/rubber_band_refresh.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _maxContentWidth = 760;

  /// True while the dashboard data is loading; the skeleton shows meanwhile.
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final load = _loadDashboard();
    if (load != null) {
      _loading = true;
      load.whenComplete(() {
        if (mounted) setState(() => _loading = false);
      });
    }
  }

  /// Fetches the dashboard data (next game, news, highlights...).
  ///
  /// Returns null while Home still uses its built-in sample data, so no
  /// skeleton is shown. When Supabase is connected, return the fetch here,
  /// e.g. `return dashboardRepository.load();`, and the skeleton will show
  /// automatically until it finishes.
  Future<void>? _loadDashboard() => null;

  Future<void> _refresh() async {
    // Dashboard data refresh can be connected to Supabase here.
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    // Home has no app bar, so set the clock/battery colour here:
    // dark icons on the light theme, light icons on the dark theme.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppColors.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          bottom: false,
          child: RubberBandRefresh(
            color: AppColors.primary,
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: _loading
                  ? const NeverScrollableScrollPhysics()
                  : const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
              slivers: [
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _maxContentWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                        // Fade from the skeleton to the real content.
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: _loading
                              ? const HomeSkeleton()
                              : const _HomeContent(),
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
    );
  }
}

// -----------------------------------------------------------------------------
// Home content
// -----------------------------------------------------------------------------

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DashboardHeader(),
        const SizedBox(height: 18),

        const HomeHero(),
        const SizedBox(height: 20),

        const NextGameCard(),
        const SizedBox(height: 32),

        const _SectionHeading(title: 'Quick Access'),
        const SizedBox(height: 12),
        const _QuickActions(),
        const SizedBox(height: 32),

        LatestNews(
          horizontal: true,
          onSeeAll: () => openRoute(context, Routes.news),
        ),
        const SizedBox(height: 32),

        const HighlightsSection(),
        const SizedBox(height: 32),

        const _AskCoachCard(),
        const SizedBox(height: 32),

        const SponsorsSection(),
        const SizedBox(height: 36),

        const _HomeFooter(),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Reusable section heading
// -----------------------------------------------------------------------------

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
    );
  }
}

// -----------------------------------------------------------------------------
// Quick actions
// -----------------------------------------------------------------------------

class _QuickActionData {
  const _QuickActionData({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  static const List<_QuickActionData> _actions = [
    _QuickActionData(
      icon: Icons.sports_basketball_rounded,
      label: 'Schedule',
      route: Routes.games,
    ),
    _QuickActionData(
      icon: Icons.groups_rounded,
      label: 'Team',
      route: Routes.roster,
    ),
    _QuickActionData(
      icon: Icons.handshake_rounded,
      label: 'Sponsors',
      route: Routes.sponsors,
    ),
    _QuickActionData(
      icon: Icons.question_answer_rounded,
      label: 'Ask Coach',
      route: Routes.askCoach,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 340 && textScale <= 1.3 ? 4 : 2;

        const gap = 12.0;

        final tileWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final action in _actions)
              SizedBox(
                width: tileWidth,
                child: _QuickActionTile(data: action),
              ),
          ],
        );
      },
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.data});

  final _QuickActionData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => openRoute(context, data.route),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.65),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(data.icon, color: AppColors.primary, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Ask the Coach
// -----------------------------------------------------------------------------

class _AskCoachCard extends StatelessWidget {
  const _AskCoachCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF123653),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -15,
            child: Icon(
              Icons.sports_basketball_rounded,
              size: 125,
              color: Colors.white.withValues(alpha: 0.055),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.question_answer_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(height: 17),
              Text(
                'Ask the Coach',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 290),
                child: Text(
                  'Have a question for the team? Send it directly to our coaching staff.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => context.push(Routes.askCoach),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Send a Question'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF123653),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Footer
// -----------------------------------------------------------------------------

class _HomeFooter extends StatelessWidget {
  const _HomeFooter();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(width: double.infinity),
        Container(
          width: 42,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          'DMV SOLDIERS',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'TOGETHER WE STAND',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Official Fan App',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
