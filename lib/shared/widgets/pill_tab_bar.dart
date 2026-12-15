import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Pill-style tabs that sit under a screen title (e.g. Schedule / Results).
/// Needs a [DefaultTabController] above it.
class PillTabBar extends StatelessWidget implements PreferredSizeWidget {
  const PillTabBar({super.key, required this.labels});

  final List<String> labels;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Container(
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TabBar(
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(9),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.onSurfaceVariant,
          labelStyle: text.titleSmall,
          unselectedLabelStyle: text.titleSmall,
          splashBorderRadius: BorderRadius.circular(9),
          tabs: [for (final l in labels) Tab(text: l, height: 36)],
        ),
      ),
    );
  }
}
