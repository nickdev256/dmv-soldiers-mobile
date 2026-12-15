import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/utils/links.dart';
import '../models/game.dart';

/// Month label above a group of games, e.g. "DECEMBER 2026".
class GamesMonthHeader extends StatelessWidget {
  const GamesMonthHeader(this.date, {super.key});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
        child: Text(
          GameFormat.monthYear(date),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
            letterSpacing: 1.4,
          ),
        ),
      ),
    );
  }
}

/// A card wrapper shared by schedule and result rows.
class _GameCard extends StatelessWidget {
  const _GameCard({required this.child, this.semanticLabel});

  final Widget child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      container: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: child,
      ),
    );
  }
}

/// Calendar-style date block: DEC / 18 / FRI.
class _DateBlock extends StatelessWidget {
  const _DateBlock(this.date);

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            GameFormat.shortMonth(date),
            style: text.labelSmall?.copyWith(color: AppColors.primary),
          ),
          Text(
            '${date.day}',
            style: text.headlineMedium?.copyWith(height: 1.15),
          ),
          Text(
            GameFormat.shortDay(date),
            style: text.labelSmall?.copyWith(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// One upcoming game: date, opponent, time and place, and a tickets button.
class ScheduleGameTile extends StatelessWidget {
  const ScheduleGameTile({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final where = game.isHome ? 'vs' : '@';

    return _GameCard(
      child: Row(
        children: [
          _DateBlock(game.tipOff),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.isHome ? 'HOME' : 'AWAY',
                  style: text.labelSmall?.copyWith(
                    color: game.isHome
                        ? AppColors.primary
                        : AppColors.secondary,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$where ${game.opponent}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${GameFormat.time(game.tipOff)} · ${game.venue}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Tickets for ${game.opponent}',
            onPressed: () => openExternalLink(context, game.ticketUrl),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primaryFixed,
              foregroundColor: AppColors.primary,
              fixedSize: const Size(44, 44),
            ),
            icon: const Icon(Icons.confirmation_number_outlined, size: 20),
          ),
        ],
      ),
    );
  }
}

/// One finished game: W/L badge, opponent and the final score.
class ResultGameTile extends StatelessWidget {
  const ResultGameTile({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final win = game.isWin;
    final badgeColor = win ? AppColors.success : AppColors.error;
    final scoreStyle = text.headlineMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return _GameCard(
      semanticLabel:
          '${win ? 'Win' : 'Loss'} ${game.isHome ? 'versus' : 'at'} '
          '${game.opponent}, ${game.dmvScore} to ${game.opponentScore}, '
          '${GameFormat.longDate(game.tipOff)}',
      child: ExcludeSemantics(
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Text(
                win ? 'W' : 'L',
                style: text.titleMedium?.copyWith(
                  color: badgeColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${game.isHome ? 'vs' : '@'} ${game.opponent}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Final · ${GameFormat.shortDate(game.tipOff)}',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${game.dmvScore}',
              style: scoreStyle?.copyWith(
                color: win ? AppColors.onSurface : AppColors.onSurfaceVariant,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text('–', style: scoreStyle),
            ),
            Text(
              '${game.opponentScore}',
              style: scoreStyle?.copyWith(
                color: win ? AppColors.onSurfaceVariant : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Season summary strip: wins, losses, win % and current streak.
class SeasonRecord extends StatelessWidget {
  const SeasonRecord({super.key, required this.results});

  /// Finished games, newest first.
  final List<Game> results;

  @override
  Widget build(BuildContext context) {
    final wins = results.where((g) => g.isWin).length;
    final losses = results.length - wins;

    var streak = '–';
    if (results.isNotEmpty) {
      final first = results.first.isWin;
      final count = results.takeWhile((g) => g.isWin == first).length;
      streak = '${first ? 'W' : 'L'}$count';
    }

    final stats = [
      ('$wins', 'WINS'),
      ('$losses', 'LOSSES'),
      (_winPct(wins, results.length), 'WIN %'),
      (streak, 'STREAK'),
    ];

    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          for (final (i, (value, label)) in stats.indexed) ...[
            if (i > 0)
              SizedBox(
                height: 36,
                child: VerticalDivider(color: AppColors.outlineVariant),
              ),
            Expanded(
              child: Semantics(
                label: '$label $value',
                excludeSemantics: true,
                child: Column(
                  children: [
                    FittedBox(child: Text(value, style: text.headlineLarge)),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: text.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Basketball style: ".750", "1.000", or "–" before any games.
  static String _winPct(int wins, int games) {
    if (games == 0) return '–';
    if (wins == games) return '1.000';
    final thousandths = (wins * 1000 / games).round().clamp(0, 999);
    return '.${thousandths.toString().padLeft(3, '0')}';
  }
}
