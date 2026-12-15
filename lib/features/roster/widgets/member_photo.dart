import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/skeleton.dart';
import '../models/team_member.dart';

/// A team member's photo, or a branded placeholder (jersey number or
/// initials on navy) until a photo is added.
class MemberPhoto extends StatelessWidget {
  const MemberPhoto({super.key, required this.member, this.circle = false});

  final TeamMember member;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final url = member.photoUrl;
    final placeholder = _Placeholder(member: member, circle: circle);
    if (url == null || url.isEmpty) return placeholder;
    return SkeletonNetworkImage(
      url,
      fit: BoxFit.cover,
      circle: circle,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.member, required this.circle});

  final TeamMember member;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final label = member.number != null ? '${member.number}' : member.initials;
    return Container(
      decoration: BoxDecoration(
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1C3850), Color(0xFF0D1B2A)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          alignment: Alignment.center,
          children: [
            if (!circle)
              Positioned(
                bottom: -c.maxHeight * 0.06,
                child: Icon(
                  Icons.person_rounded,
                  size: c.maxHeight * 0.8,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            Text(
              label,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white.withValues(alpha: circle ? 0.95 : 0.9),
                fontSize: c.maxHeight * (circle ? 0.38 : 0.34),
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small orange-on-tint chip, e.g. "GUARD".
class PositionChip extends StatelessWidget {
  const PositionChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primaryFixed,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.primary,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
