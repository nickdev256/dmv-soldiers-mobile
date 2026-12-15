import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/utils/links.dart';

/// The next DMV Soldiers game: both teams, a live countdown, when and
/// where, and buttons for tickets and the live stream.
class NextGameCard extends StatelessWidget {
  const NextGameCard({
    super.key,
    this.opponent = 'OPPONENT TEAM',
    this.gameDate,
    this.gameTime = 'Time to be announced',
    this.venue = 'Venue to be announced',
    this.ticketUrl,
    this.liveUrl,
  });

  final String opponent;
  final DateTime? gameDate;
  final String gameTime;
  final String venue;
  final String? ticketUrl;
  final String? liveUrl;

  String _formattedDate() {
    if (gameDate == null) return 'Date to be announced';

    // US order: Friday, December 18, 2026
    return '${_weekday(gameDate!.weekday)}, '
        '${_month(gameDate!.month)} ${gameDate!.day}, '
        '${gameDate!.year}';
  }

  String _weekday(int day) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[day - 1];
  }

  String _month(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasDate = gameDate != null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Orange strip: what this card is and its status.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            color: AppColors.primaryContainer,
            child: Row(
              children: [
                const Icon(
                  Icons.sports_basketball_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'NEXT GAME',
                    style: text.labelMedium?.copyWith(
                      color: Colors.white,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                Text(
                  hasDate ? _shortDate(gameDate!) : 'SCHEDULE PENDING',
                  style: text.labelMedium?.copyWith(
                    color: Colors.white,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: _Team(
                        name: 'DMV SOLDIERS',
                        tag: 'HOME',
                        badge: _LogoBadge(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 22),
                      child: Text(
                        'VS',
                        style: text.headlineMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _Team(
                        name: opponent,
                        tag: 'AWAY',
                        badge: _InitialsBadge(name: opponent),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (hasDate)
                  _Countdown(gameDate: gameDate!)
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.event_available_rounded,
                          color: AppColors.secondary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'The schedule is coming soon. We will remind '
                            'you before tip-off.',
                            style: text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                _InfoLine(
                  icon: Icons.calendar_today_rounded,
                  text: _formattedDate(),
                ),
                _InfoLine(icon: Icons.schedule_rounded, text: gameTime),
                _InfoLine(icon: Icons.location_on_outlined, text: venue),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => openExternalLink(context, ticketUrl),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 50),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        icon: const Icon(
                          Icons.confirmation_number_outlined,
                          size: 20,
                        ),
                        label: const FittedBox(child: Text('Tickets')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => openExternalLink(context, liveUrl),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 50),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        icon: const Icon(
                          Icons.play_circle_outline_rounded,
                          size: 20,
                        ),
                        label: const FittedBox(child: Text('Watch Live')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _shortDate(DateTime d) =>
      '${_weekday(d.weekday).substring(0, 3).toUpperCase()} '
      '${_month(d.month).substring(0, 3).toUpperCase()} ${d.day}';
}

class _Team extends StatelessWidget {
  const _Team({required this.name, required this.tag, required this.badge});

  final String name;
  final String tag;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        SizedBox(width: 72, height: 72, child: badge),
        const SizedBox(height: 10),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          tag,
          style: text.labelSmall?.copyWith(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Image.asset(
        'assets/images/logo.png',
        cacheWidth: (72 * MediaQuery.devicePixelRatioOf(context)).round(),
        semanticLabel: 'DMV Soldiers logo',
      ),
    );
  }
}

/// Placeholder crest for an opponent until their logo is added.
class _InitialsBadge extends StatelessWidget {
  const _InitialsBadge({required this.name});

  final String name;

  String get _initials {
    final words = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && w.toUpperCase() != 'TEAM')
        .toList();
    if (words.isEmpty) return '?';
    return words.take(2).map((w) => w[0]).join().toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outlineVariant),
      ),
      // Until the real opponent is set, show a plain crest, not a letter.
      child: name.trim().toUpperCase() == 'OPPONENT TEAM'
          ? Icon(
              Icons.shield_outlined,
              size: 32,
              color: AppColors.onSecondaryContainer,
            )
          : Text(
              _initials,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.onSecondaryContainer,
              ),
            ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

/// Days / hours / minutes until tip-off, updated every minute.
class _Countdown extends StatefulWidget {
  const _Countdown({required this.gameDate});

  final DateTime gameDate;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final left = widget.gameDate.difference(DateTime.now());

    if (left.isNegative) {
      return Center(
        child: Text(
          left.inHours > -3 ? 'GAME IN PROGRESS' : 'FINAL',
          style: text.headlineSmall?.copyWith(color: AppColors.primary),
        ),
      );
    }

    final parts = [
      (left.inDays, 'DAYS'),
      (left.inHours % 24, 'HRS'),
      (left.inMinutes % 60, 'MIN'),
    ];

    return Semantics(
      label:
          'Tip-off in ${left.inDays} days, ${left.inHours % 24} hours and '
          '${left.inMinutes % 60} minutes',
      excludeSemantics: true,
      child: Row(
        children: [
          for (final (i, (value, label)) in parts.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      value.toString().padLeft(2, '0'),
                      style: text.displaySmall?.copyWith(
                        fontSize: 34,
                        height: 1.1,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      label,
                      style: text.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 1.2,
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
}
