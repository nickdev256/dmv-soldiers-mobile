import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/pill_tab_bar.dart';
import '../../../shared/widgets/skeleton.dart';
import '../models/team_member.dart';
import '../widgets/roster_tiles.dart';
import 'player_profile_screen.dart';
import '../../../shared/widgets/photo_header.dart';
import '../../../shared/widgets/rubber_band_refresh.dart';

/// The Team tab: players (filterable by position) and coaching staff.
class RosterScreen extends StatefulWidget {
  const RosterScreen({super.key, this.members});

  /// Players and coaches to show. Leave null until the roster comes from
  /// Supabase; the empty states show meanwhile.
  final List<TeamMember>? members;

  @override
  State<RosterScreen> createState() => _RosterScreenState();
}

class _RosterScreenState extends State<RosterScreen> {
  bool _loading = false;

  /// null = all positions.
  Position? _filter;

  @override
  void initState() {
    super.initState();
    final load = _loadRoster();
    if (load != null) {
      _loading = true;
      load.whenComplete(() {
        if (mounted) setState(() => _loading = false);
      });
    }
  }

  /// Fetches the roster. Returns null while there is no backend yet, so
  /// no skeleton shows. When Supabase is connected, return the fetch here
  /// and pass the members in; the skeleton shows until it finishes.
  Future<void>? _loadRoster() => null;

  Future<void> _refresh() async {
    // Re-fetch the roster from Supabase here.
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  void _openPlayer(TeamMember player) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayerProfileScreen(player: player),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.members ?? const <TeamMember>[];
    final players = all.where((m) => m.isPlayer).toList()
      ..sort((a, b) => (a.number ?? 999).compareTo(b.number ?? 999));
    final coaches = all.where((m) => !m.isPlayer).toList();
    final shown = _filter == null
        ? players
        : players.where((p) => p.position == _filter).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const PhotoHeaderBar(
          image: TeamPhotos.dunk,
          title: 'The Team',
          subtitle: 'Meet the DMV Soldiers',
          alignment: Alignment(0, -0.82),
          bottom: PillTabBar(labels: ['Players', 'Coaches']),
        ),
        body: TabBarView(
          children: [
            _loading
                ? const _RosterSkeleton()
                : players.isEmpty
                ? _EmptyScroll(
                    onRefresh: _refresh,
                    child: const EmptyState(
                      icon: Icons.groups_rounded,
                      title: 'Roster coming soon',
                      message:
                          'Player profiles, jersey numbers and positions '
                          'will show here once the roster is announced.',
                    ),
                  )
                : RubberBandRefresh(
                    color: AppColors.primary,
                    onRefresh: _refresh,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        SliverToBoxAdapter(
                          child: _PositionFilter(
                            selected: _filter,
                            onSelected: (p) => setState(() => _filter = p),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
                          sliver: SliverGrid.builder(
                            itemCount: shown.length,
                            gridDelegate: _PlayerGridDelegate(
                              textScale: MediaQuery.textScalerOf(
                                context,
                              ).scale(1),
                            ),
                            itemBuilder: (context, i) => PlayerCard(
                              player: shown[i],
                              onTap: () => _openPlayer(shown[i]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            _loading
                ? const _RosterSkeleton()
                : coaches.isEmpty
                ? _EmptyScroll(
                    onRefresh: _refresh,
                    child: const EmptyState(
                      icon: Icons.sports_rounded,
                      title: 'Coaching staff coming soon',
                      message:
                          'Meet the coaches behind the team here once '
                          'the staff is announced.',
                    ),
                  )
                : RubberBandRefresh(
                    color: AppColors.primary,
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                      children: [for (final c in coaches) CoachTile(coach: c)],
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

/// Two cards per row on phones, more on tablets. Rows get taller when the
/// phone uses larger text, so names never get cut off.
class _PlayerGridDelegate extends SliverGridDelegateWithMaxCrossAxisExtent {
  _PlayerGridDelegate({required double textScale})
    : super(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        // Photo is 0.9 aspect; the name block below needs ~64px at 1x.
        childAspectRatio: 0.9 / (1 + 0.42 * textScale.clamp(1.0, 2.0)),
      );
}

class _PositionFilter extends StatelessWidget {
  const _PositionFilter({required this.selected, required this.onSelected});

  final Position? selected;
  final ValueChanged<Position?> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <(Position?, String)>[
      (null, 'All'),
      for (final p in Position.values) (p, '${p.label}s'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          for (final (pos, label) in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: selected == pos,
                onSelected: (_) => onSelected(pos),
                showCheckmark: false,
                labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected == pos
                      ? Colors.white
                      : AppColors.onSurfaceVariant,
                ),
                selectedColor: AppColors.primaryContainer,
                backgroundColor: AppColors.surfaceContainerLowest,
                side: BorderSide(
                  color: selected == pos
                      ? AppColors.primaryContainer
                      : AppColors.outlineVariant,
                ),
                shape: const StadiumBorder(),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyScroll extends StatelessWidget {
  const _EmptyScroll({required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RubberBandRefresh(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _RosterSkeleton extends StatelessWidget {
  const _RosterSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
        itemCount: 6,
        gridDelegate: _PlayerGridDelegate(textScale: 1),
        itemBuilder: (_, _) => const SkeletonBox(radius: 16),
      ),
    );
  }
}
