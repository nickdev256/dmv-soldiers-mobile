import 'package:flutter/material.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/pill_tab_bar.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../home/widgets/next_game_card.dart';
import '../models/game.dart';
import '../widgets/game_tiles.dart';
import '../../../shared/widgets/photo_header.dart';

/// The Games tab: the season schedule and past results.
class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key, this.games});

  /// Games to show. Leave null until the schedule comes from Supabase;
  /// the empty states show meanwhile.
  final List<Game>? games;

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  /// True while games are loading; skeleton rows show meanwhile.
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final load = _loadGames();
    if (load != null) {
      _loading = true;
      load.whenComplete(() {
        if (mounted) setState(() => _loading = false);
      });
    }
  }

  /// Fetches the schedule. Returns null while there is no backend yet, so
  /// no skeleton shows. When Supabase is connected, return the fetch here
  /// and pass the games in; the skeleton shows until it finishes.
  Future<void>? _loadGames() => null;

  Future<void> _refresh() async {
    // Re-fetch the schedule from Supabase here.
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.games ?? const <Game>[];
    final upcoming = all.where((g) => !g.isFinal).toList()
      ..sort((a, b) => a.tipOff.compareTo(b.tipOff));
    final results = all.where((g) => g.isFinal).toList()
      ..sort((a, b) => b.tipOff.compareTo(a.tipOff));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: PhotoHeaderBar(
          image: TeamPhotos.gameBall,
          title: 'Games',
          subtitle: 'Schedule, scores and tickets',
          alignment: Alignment.topCenter,
          bottom: PillTabBar(
            labels: [
              'Schedule',
              results.isEmpty ? 'Results' : 'Results (${results.length})',
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _GamesList(
              loading: _loading,
              onRefresh: _refresh,
              empty: EmptyState(
                icon: Icons.calendar_month_rounded,
                title: 'Schedule coming soon',
                message:
                    'DMV Soldiers games will show here as soon as the '
                    'season schedule is out.',
                action: FilledButton.tonalIcon(
                  onPressed: () => openRoute(context, Routes.accountSettings),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryFixed,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 48),
                  ),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Get game reminders'),
                ),
              ),
              children: [
                if (upcoming.isNotEmpty) ...[
                  const _ListLabel('NEXT UP'),
                  NextGameCard(
                    opponent: upcoming.first.opponent,
                    gameDate: upcoming.first.tipOff,
                    gameTime: GameFormat.time(upcoming.first.tipOff),
                    venue: upcoming.first.venue,
                    ticketUrl: upcoming.first.ticketUrl,
                    liveUrl: upcoming.first.liveUrl,
                  ),
                  const SizedBox(height: 18),
                  ..._byMonth(
                    upcoming.skip(1),
                    (g) => ScheduleGameTile(game: g),
                  ),
                ],
              ],
            ),
            _GamesList(
              loading: _loading,
              onRefresh: _refresh,
              empty: const EmptyState(
                icon: Icons.emoji_events_outlined,
                title: 'No results yet',
                message:
                    'Final scores and the season record will show here '
                    'after each game.',
              ),
              children: [
                if (results.isNotEmpty) ...[
                  const _ListLabel('SEASON RECORD'),
                  SeasonRecord(results: results),
                  ..._byMonth(results, (g) => ResultGameTile(game: g)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Games with a month header above each new month.
  static List<Widget> _byMonth(
    Iterable<Game> games,
    Widget Function(Game) tile,
  ) {
    final out = <Widget>[];
    DateTime? month;
    for (final g in games) {
      if (month == null ||
          g.tipOff.month != month.month ||
          g.tipOff.year != month.year) {
        month = g.tipOff;
        out.add(GamesMonthHeader(g.tipOff));
      }
      out.add(tile(g));
    }
    return out;
  }
}

class _ListLabel extends StatelessWidget {
  const _ListLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
            letterSpacing: 1.4,
          ),
        ),
      ),
    );
  }
}

/// A scrollable, pull-to-refresh list that shows skeleton rows while
/// loading and [empty] when there is nothing to show.
class _GamesList extends StatelessWidget {
  const _GamesList({
    required this.loading,
    required this.onRefresh,
    required this.empty,
    required this.children,
  });

  final bool loading;
  final Future<void> Function() onRefresh;
  final Widget empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (loading) return const _GamesSkeleton();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: children.isEmpty
          ? LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: Center(child: empty),
                ),
              ),
            )
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                  children: children,
                ),
              ),
            ),
    );
  }
}

/// Grey game rows shown while the schedule loads.
class _GamesSkeleton extends StatelessWidget {
  const _GamesSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          const SkeletonLine(width: 70, height: 11),
          const SizedBox(height: 12),
          const SkeletonBox(height: 450, radius: 20),
          const SizedBox(height: 22),
          const SkeletonLine(width: 110, height: 11),
          const SizedBox(height: 12),
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: SkeletonBox(height: 86, radius: 16),
            ),
        ],
      ),
    );
  }
}
