import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/widgets/arrow_label.dart';
import '../onboarding_sample_data.dart';
import '../widgets/onboarding_widgets.dart';

/// Step 2 of 2 – Game day preview (Stitch: 03_fan_experience_intro).
class FanExperienceStep extends StatelessWidget {
  const FanExperienceStep({
    super.key,
    required this.onGetStarted,
    required this.onBack,
  });

  final VoidCallback onGetStarted;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              const _PreviewCollage(),
              const SizedBox(height: 28),
              Text.rich(
                const TextSpan(
                  text: 'YOUR TEAM.\n',
                  children: [
                    TextSpan(
                      text: 'CLOSER THAN EVER.',
                      style: TextStyle(color: AppColors.primaryContainer),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: text.displayMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Direct access to official game tickets via Hometown '
                'Ticketing, live stream feeds, player profiles, coach '
                'chalk-talk, and game day action.',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              const Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  InfoChip(
                    label: 'Instant Mobile Entry',
                    icon: Icons.bolt,
                    foreground: AppColors.onSurfaceVariant,
                  ),
                  InfoChip(
                    label: 'Full Court HD',
                    icon: Icons.videocam_outlined,
                    foreground: AppColors.onSurfaceVariant,
                  ),
                  InfoChip(
                    label: 'Soldier Nation Perks',
                    icon: Icons.groups_outlined,
                    foreground: AppColors.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: onGetStarted,
                child: const ArrowLabel('GET STARTED'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.chevron_left),
                label: const Text('BACK'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The overlapping recap, player and next-game cards at the top.
class _PreviewCollage extends StatelessWidget {
  const _PreviewCollage();

  @override
  Widget build(BuildContext context) {
    // Card widths follow the screen width so small phones still fit.
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth * 0.52;
        return SizedBox(
          height: 360,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: 24,
                width: cardWidth,
                child: Transform.rotate(
                  angle: -5 * math.pi / 180,
                  child: const _RecapCard(),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                width: cardWidth,
                child: Transform.rotate(
                  angle: 4 * math.pi / 180,
                  child: const _PlayerCard(),
                ),
              ),
              const Positioned(
                left: 12,
                right: 12,
                bottom: 0,
                child: _NextGameCard(),
              ),
            ],
          ),
        );
      },
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
  color: AppColors.surfaceContainerLowest,
  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
  boxShadow: [
    BoxShadow(
      color: AppColors.onSurface.withValues(alpha: 0.10),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ],
);

class _RecapCard extends StatelessWidget {
  const _RecapCard();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      decoration: _cardDecoration(),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radius + 2),
            child: SizedBox(
              height: 110,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const PhotoPlaceholder(
                    icon: Icons.play_circle_outline,
                    iconSize: 40,
                    iconAlignment: Alignment(0.7, -0.1),
                  ),
                  const Positioned(
                    top: 8,
                    left: 8,
                    child: InfoChip(
                      label: 'RECAP',
                      icon: Icons.play_arrow,
                      background: AppColors.primaryContainer,
                      foreground: Colors.white,
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 8,
                    child: Text(
                      OnboardingSample.recapTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineSmall?.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Text(
              OnboardingSample.recapMeta,
              style: text.labelMedium?.copyWith(color: AppColors.secondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      decoration: _cardDecoration(),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.secondaryContainer,
                child: Icon(Icons.person, color: AppColors.secondary),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.onSurface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  OnboardingSample.playerNumber,
                  style: text.labelLarge?.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  OnboardingSample.playerPosition,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge?.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(OnboardingSample.playerName, style: text.headlineSmall),
          Text(
            OnboardingSample.playerNickname,
            style: text.bodySmall?.copyWith(color: AppColors.secondary),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final (label, value) in OnboardingSample.playerStats)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Text(label, style: text.labelSmall),
                          Text(
                            value,
                            style: text.headlineSmall?.copyWith(
                              color: label == 'SPG' ? AppColors.primary : null,
                            ),
                          ),
                        ],
                      ),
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

class _NextGameCard extends StatelessWidget {
  const _NextGameCard();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    Widget teamBox(String label, {required bool dark}) => Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: dark ? AppColors.onSurface : AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Text(
        label,
        style: text.headlineSmall?.copyWith(
          color: dark ? Colors.white : AppColors.primary,
        ),
      ),
    );

    return Container(
      decoration: _cardDecoration(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Both sides take only the room they need; they shrink with an
          // ellipsis only when the card is genuinely too narrow.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: InfoChip(
                  label: 'NEXT GAME',
                  icon: Icons.circle,
                  iconColor: AppColors.primaryContainer,
                  background: AppColors.primaryFixed,
                  foreground: AppColors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 18,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'HOMETOWN TIX',
                        overflow: TextOverflow.ellipsis,
                        style: text.labelMedium?.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              teamBox('DMV', dark: true),
              const SizedBox(width: 8),
              Expanded(
                child: _TeamLabel(
                  name: OnboardingSample.homeName,
                  detail: OnboardingSample.homeRecord,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'VS',
                  style: text.headlineSmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ),
              Expanded(
                child: _TeamLabel(
                  name: OnboardingSample.awayName,
                  detail: OnboardingSample.awayRecord,
                  alignEnd: true,
                ),
              ),
              const SizedBox(width: 8),
              teamBox(OnboardingSample.awayShort, dark: false),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    OnboardingSample.venue,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
                ),
                Text(OnboardingSample.tipOff, style: text.labelMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamLabel extends StatelessWidget {
  const _TeamLabel({
    required this.name,
    required this.detail,
    this.alignEnd = false,
  });

  final String name;
  final String detail;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.headlineSmall,
        ),
        Text(
          detail,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.labelSmall?.copyWith(color: AppColors.outline),
        ),
      ],
    );
  }
}
