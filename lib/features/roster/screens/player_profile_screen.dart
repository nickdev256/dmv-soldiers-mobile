import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../models/team_member.dart';
import '../widgets/member_photo.dart';

/// A player's page: big photo with name and number, quick facts,
/// season averages and bio.
class PlayerProfileScreen extends StatefulWidget {
  const PlayerProfileScreen({super.key, required this.player});

  final TeamMember player;

  @override
  State<PlayerProfileScreen> createState() => _PlayerProfileScreenState();
}

class _PlayerProfileScreenState extends State<PlayerProfileScreen> {
  final _scroll = ScrollController();

  /// The top-bar name shows only once the big name has scrolled away.
  bool _showTitle = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final show = _scroll.offset > _expandedHeight(context) - 120;
      if (show != _showTitle) setState(() => _showTitle = show);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  static double _expandedHeight(BuildContext context) =>
      (MediaQuery.sizeOf(context).width * 1.05).clamp(320, 520);

  TeamMember get player => widget.player;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    final facts = [
      if (player.height != null) ('HEIGHT', player.height!),
      if (player.position != null) ('POSITION', player.position!.label),
      if (player.hometown != null) ('HOMETOWN', player.hometown!),
      if (player.college != null) ('COLLEGE', player.college!),
    ];

    return Scaffold(
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: _expandedHeight(context),
            backgroundColor: const Color(0xFF0A0E15),
            foregroundColor: Colors.white,
            title: AnimatedOpacity(
              opacity: _showTitle ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Text(player.name),
            ),
            titleTextStyle: text.headlineSmall?.copyWith(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: EdgeInsets.zero,
              title: const SizedBox.shrink(),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'player-${player.name}',
                    child: MemberPhoto(member: player),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, 0.25, 0.6, 1],
                        colors: [
                          Color(0x99000000),
                          Color(0x00000000),
                          Color(0x00000000),
                          Color(0xF2060A10),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (player.number != null)
                          Text(
                            '#${player.number}',
                            style: text.headlineLarge?.copyWith(
                              color: const Color(0xFFFFB27A),
                            ),
                          ),
                        Text(
                          player.name.toUpperCase(),
                          style: text.displayLarge?.copyWith(
                            color: Colors.white,
                            height: 1.05,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            sliver: SliverList.list(
              children: [
                if (facts.isNotEmpty)
                  _Panel(
                    child: Wrap(
                      runSpacing: 14,
                      children: [
                        for (final (label, value) in facts)
                          FractionallySizedBox(
                            widthFactor: 0.5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: text.labelSmall?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(value, style: text.titleMedium),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                if (player.hasStats) ...[
                  const SizedBox(height: 22),
                  _Heading('Season Averages'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final (i, (value, label)) in [
                        (player.pointsPerGame, 'PPG'),
                        (player.reboundsPerGame, 'RPG'),
                        (player.assistsPerGame, 'APG'),
                      ].indexed) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: _Panel(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Semantics(
                              label: '$label ${value ?? 'not available'}',
                              excludeSemantics: true,
                              child: Column(
                                children: [
                                  Text(
                                    value?.toStringAsFixed(1) ?? '–',
                                    style: text.displaySmall?.copyWith(
                                      fontSize: 30,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    label,
                                    style: text.labelSmall?.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                if (player.bio != null) ...[
                  const SizedBox(height: 22),
                  _Heading('About'),
                  const SizedBox(height: 8),
                  Text(
                    player.bio!,
                    style: text.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: child,
    );
  }
}
