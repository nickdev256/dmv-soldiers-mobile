
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';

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

  Future<void> _openLink(BuildContext context, String? url) async {
    if (url == null || url.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This link has not been configured yet.'),
        ),
      );
      return;
    }

    final uri = Uri.tryParse(url);

    if (uri == null ||
        !uri.hasScheme ||
        !['http', 'https'].contains(uri.scheme)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The supplied link is invalid.'),
        ),
      );
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open this link.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open this link.')),
        );
      }
    }
  }

  String _formattedDate() {
    if (gameDate == null) return 'Date to be announced';

    return '${_weekday(gameDate!.weekday)}, '
        '${gameDate!.day} ${_month(gameDate!.month)} '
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

  String _countdown() {
    if (gameDate == null) return 'FIXTURE NOT CONFIRMED';

    final difference = gameDate!.difference(DateTime.now());

    if (difference.isNegative) return 'GAME DATE PASSED';
    if (difference.inDays == 0) return 'GAME DAY';
    if (difference.inDays == 1) return '1 DAY TO GO';

    return '${difference.inDays} DAYS TO GO';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'NEXT GAME',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  gameDate == null ? 'SCHEDULE PENDING' : 'UPCOMING',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: _buildTeam(
                  first: 'DMV',
                  second: 'SOLDIERS',
                  isHomeTeam: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'VS',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Expanded(
                child: _buildTeam(
                  first: opponent,
                  second: 'OPPONENT',
                  isHomeTeam: false,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _countdown(),
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
          const Divider(color: AppColors.outlineVariant),
          const SizedBox(height: 15),

          _buildDetail(
            Icons.calendar_month_outlined,
            _formattedDate(),
          ),
          const SizedBox(height: 15),
          _buildDetail(
            Icons.access_time_rounded,
            gameTime,
          ),
          const SizedBox(height: 15),
          _buildDetail(
            Icons.location_on_outlined,
            venue,
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openLink(context, ticketUrl),
                  icon: const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                  ),
                  label: const Text('Buy Tickets'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openLink(context, liveUrl),
                  icon: const Icon(
                    Icons.play_circle_outline,
                    size: 18,
                  ),
                  label: const Text('Watch Live'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(
                      color: AppColors.secondary,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeam({
    required String first,
    required String second,
    required bool isHomeTeam,
  }) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: isHomeTeam
                ? AppColors.primary.withValues(alpha: 0.10)
                : AppColors.secondary.withValues(alpha: 0.10),
            shape: BoxShape.circle,
            border: Border.all(
              color: isHomeTeam
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : AppColors.secondary.withValues(alpha: 0.25),
            ),
          ),
          child: Icon(
            Icons.shield_outlined,
            color: isHomeTeam
                ? AppColors.primary
                : AppColors.secondary,
            size: 34,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          first,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          second,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.onSurfaceVariant,
            fontSize: 10,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildDetail(IconData icon, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: AppColors.secondary,
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
