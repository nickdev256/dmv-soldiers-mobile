import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Top of the forgot-password, verify-code and new-password screens:
/// step progress (when part of the reset flow), an icon tile, a title and
/// a short explanation.
class AuthStepHeader extends StatelessWidget {
  const AuthStepHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.step,
    this.totalSteps = 3,
    this.highlight,
  });

  final IconData icon;
  final String title;
  final String message;

  /// 1-based step in the password reset flow; null hides the progress bar.
  final int? step;
  final int totalSteps;

  /// Extra line shown under the message, e.g. the email the code went to.
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (step != null) ...[
          Semantics(
            label: 'Step $step of $totalSteps',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (var i = 1; i <= totalSteps; i++) ...[
                      if (i > 1) const SizedBox(width: 6),
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 4,
                          decoration: BoxDecoration(
                            color: i <= step!
                                ? AppColors.primaryContainer
                                : AppColors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'STEP $step OF $totalSteps',
                  style: text.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
        ],
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primaryFixed,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, size: 28, color: AppColors.primary),
        ),
        const SizedBox(height: 22),
        Semantics(header: true, child: Text(title, style: text.headlineLarge)),
        const SizedBox(height: 8),
        Text(
          message,
          style: text.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
        ),
        if (highlight != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.mail_outline_rounded,
                  size: 18,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    highlight!,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
