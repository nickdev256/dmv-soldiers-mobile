import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/widgets/arrow_label.dart';
import '../widgets/onboarding_widgets.dart';

/// Step 1 of 2 – Identity (Stitch: 02_team_introduction).
class TeamIntroStep extends StatelessWidget {
  const TeamIntroStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HeroCard(),
              const SizedBox(height: 20),
              const InfoChip(
                label: 'THE BASKETBALL LEAGUE',
                icon: Icons.sports_basketball_outlined,
                background: AppColors.secondaryContainer,
                foreground: AppColors.onSecondaryContainer,
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  text: 'RISING STRONG. BUILT FOR ',
                  children: [
                    TextSpan(
                      text: 'GREATNESS.',
                      style: TextStyle(color: AppColors.primaryContainer),
                    ),
                  ],
                ),
                style: text.displayMedium,
              ),
              const SizedBox(height: 10),
              Text(
                'Representing Washington D.C., Maryland, and Virginia with '
                'elite professional basketball in The Basketball League. '
                'High-octane defense, community grit, and championship '
                'culture.',
                style: text.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Expanded(
                    child: _StatTile(value: '3', label: 'STATES UNITED'),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _StatTile(
                      value: '100%',
                      label: 'GRIT & PACE',
                      highlight: true,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _StatTile(value: '1', label: 'SHARED GOAL'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const _CommunityCard(),
              const SizedBox(height: 24),
              FilledButton(onPressed: onNext, child: const ArrowLabel('NEXT')),
              const SizedBox(height: 12),
              Center(
                child: Text('STEP 1 OF 2 • IDENTITY', style: text.labelMedium),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.labelLarge;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: AspectRatio(
        aspectRatio: 1.12,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const PhotoPlaceholder(),
            // Bottom fade so the caption stays readable on any photo.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC0E1726)],
                ),
              ),
            ),
            Positioned(
              top: 14,
              left: 14,
              child: InfoChip(
                label: 'TBL OFFICIAL FRANCHISE',
                icon: Icons.circle,
                iconColor: AppColors.primaryContainer,
                background: Colors.black.withValues(alpha: 0.35),
                foreground: Colors.white,
              ),
            ),
            Positioned(
              left: 20,
              bottom: 18,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CAPITAL REGION PRIDE',
                    style: label?.copyWith(color: Colors.white),
                  ),
                  Text(
                    'DMV SOLDIERS',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineLarge?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        children: [
          FittedBox(
            child: Text(
              value,
              style: text.displaySmall?.copyWith(
                color: highlight
                    ? AppColors.primaryContainer
                    : AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              label,
              style: text.labelMedium?.copyWith(color: AppColors.secondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunityCard extends StatelessWidget {
  const _CommunityCard();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: const Icon(
              Icons.stadium_outlined,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Community & Youth Camps',
                  style: text.labelLarge?.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  'Inspiring the next generation across the DMV.',
                  style: text.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
