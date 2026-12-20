import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import 'rubber_band_loader.dart';

/// A titled group of rows in one rounded card, like iPhone Settings.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    this.title,
    this.footer,
    required this.children,
  });

  /// Small uppercase label above the card.
  final String? title;

  /// Small note under the card.
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text(
                  title!.toUpperCase(),
                  style: text.labelMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 60,
                        color: AppColors.outlineVariant,
                      ),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(footer!, style: text.bodySmall),
            ),
        ],
      ),
    );
  }
}

/// One row: icon tile, title (and optional subtitle), then a value,
/// a custom trailing widget, or a chevron when it opens something.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Short text on the right, e.g. the current setting.
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Red, for sign out and delete.
  final bool destructive;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accent = destructive ? AppColors.error : AppColors.primary;

    Widget? end = trailing;
    if (loading) {
      end = const SizedBox(
        width: 30,
        height: 20,
        child: RubberBandLoader(strokeWidth: 2),
      );
    } else if (end == null && onTap != null) {
      end = Icon(Icons.chevron_right_rounded, color: AppColors.outline);
    }

    return InkWell(
      onTap: loading ? null : onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: destructive
                      ? AppColors.errorContainer
                      : AppColors.primaryFixed,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 19, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.bodyLarge?.copyWith(
                        fontSize: 16,
                        color: destructive ? AppColors.error : null,
                        fontWeight: destructive ? FontWeight.w600 : null,
                      ),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: text.bodySmall),
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    value!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
              if (end != null) ...[const SizedBox(width: 6), end],
            ],
          ),
        ),
      ),
    );
  }
}
