
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class NextGameCard extends StatelessWidget {
  const NextGameCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NEXT GAME',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryFixed,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'UPCOMING',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTeam('DMV', 'SOLDIERS'),
              Text(
                'VS',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildTeam('OPPONENT', 'TEAM'),
            ],
          ),

          const SizedBox(height: 22),
          const Divider(color: AppColors.outlineVariant),
          const SizedBox(height: 16),

          _buildDetail(
            Icons.calendar_today_outlined,
            'Date to be announced',
          ),
          const SizedBox(height: 12),
          _buildDetail(
            Icons.access_time_rounded,
            'Game time to be announced',
          ),
          const SizedBox(height: 12),
          _buildDetail(
            Icons.location_on_outlined,
            'Venue to be announced',
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                  ),
                  label: const Text('Buy Tickets'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.play_circle_outline, size: 18),
                  label: const Text('Watch Live'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeam(String first, String second) {
    return Column(
      children: [
        Container(
          height: 58,
          width: 58,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.shield_outlined,
            color: AppColors.secondary,
            size: 30,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          first,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: AppColors.onSurface,
          ),
        ),
        Text(
          second,
          style: const TextStyle(
            color: AppColors.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildDetail(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
