
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';

class TeamShortcuts extends StatelessWidget {
  const TeamShortcuts({super.key});

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature will be available soon.'),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final shortcuts = [
      const _ShortcutData(
        icon: Icons.groups_rounded,
        title: 'Team & Roster',
        subtitle: 'Meet our players and coaches',
        color: AppColors.primary,
        route: Routes.roster,
      ),
      const _ShortcutData(
        icon: Icons.calendar_month_rounded,
        title: 'Games & Results',
        subtitle: 'Fixtures, scores and results',
        color: AppColors.secondary,
        feature: 'Games and results',
      ),
      const _ShortcutData(
        icon: Icons.handshake_rounded,
        title: 'Sponsors',
        subtitle: 'Meet our valued partners',
        color: AppColors.primary,
        feature: 'Sponsors',
      ),
      const _ShortcutData(
        icon: Icons.question_answer_rounded,
        title: 'Ask the Coach',
        subtitle: 'Send your questions to the team',
        color: AppColors.secondary,
        feature: 'Ask the Coach',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explore DMV Soldiers',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Everything you need to stay connected with your team.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),

        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 520 ? 3 : 2;

            return GridView.builder(
              itemCount: shortcuts.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 155,
              ),
              itemBuilder: (context, index) {
                return _ShortcutItem(
                  data: shortcuts[index],
                  onTap: () {
                    final route = shortcuts[index].route;

                    if (route != null) {
                      context.push(route);
                    } else {
                      _showComingSoon(
                        context,
                        shortcuts[index].feature!,
                      );
                    }
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _ShortcutData {
  const _ShortcutData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.route,
    this.feature,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String? route;
  final String? feature;
}

class _ShortcutItem extends StatelessWidget {
  const _ShortcutItem({
    required this.data,
    required this.onTap,
  });

  final _ShortcutData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.65),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: data.color.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      data.icon,
                      color: data.color,
                      size: 23,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 18,
                    color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                data.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
