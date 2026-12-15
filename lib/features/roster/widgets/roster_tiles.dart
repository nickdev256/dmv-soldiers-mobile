import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../models/team_member.dart';
import 'member_photo.dart';

/// Player card for the roster grid: photo with jersey number, name and
/// position. Tap opens the player's profile.
class PlayerCard extends StatelessWidget {
  const PlayerCard({super.key, required this.player, required this.onTap});

  final TeamMember player;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final number = player.number;

    return Semantics(
      button: true,
      label:
          '${player.name}${number != null ? ', number $number' : ''}'
          '${player.position != null ? ', ${player.position!.label}' : ''}',
      excludeSemantics: true,
      child: Material(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The photo takes the space left after the name, so larger
                // text sizes shrink the photo a little instead of cutting
                // off the name.
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'player-${player.name}',
                        child: MemberPhoto(member: player),
                      ),
                      if (number != null && player.photoUrl != null)
                        Positioned(
                          left: 10,
                          top: 8,
                          child: Text(
                            '#$number',
                            style: text.headlineMedium?.copyWith(
                              color: Colors.white,
                              shadows: const [
                                Shadow(blurRadius: 8, color: Colors.black54),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        player.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (number != null) '#$number',
                          if (player.position != null) player.position!.label,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ],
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

/// One coach or staff member: round photo, name and title.
class CoachTile extends StatelessWidget {
  const CoachTile({super.key, required this.coach});

  final TeamMember coach;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: MemberPhoto(member: coach, circle: true),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (coach.role != null) PositionChip(coach.role!),
                const SizedBox(height: 6),
                Text(coach.name, style: text.titleMedium),
                if (coach.bio != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    coach.bio!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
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
