import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';

/// Details the club still has to confirm before release.
abstract final class LegalInfo {
  static const lastUpdated = 'December 15, 2026';

  /// Set once the club confirms a privacy contact email.
  static const String? contactEmail = null;

  static String get contact =>
      contactEmail ?? 'the DMV Soldiers team through its official channels';

  /// Shown at the top until the club's lawyer approves the text.
  static const isDraft = true;
}

class LegalSection {
  const LegalSection(this.title, this.paragraphs, {this.bullets = const []});

  final String title;
  final List<String> paragraphs;
  final List<String> bullets;
}

/// Shared layout for the Privacy Policy and Terms of Service.
class LegalPage extends StatelessWidget {
  const LegalPage({
    super.key,
    required this.title,
    required this.summary,
    required this.sections,
  });

  final String title;

  /// "The short version" box at the top.
  final List<String> summary;
  final List<LegalSection> sections;

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => _goBack(context),
          tooltip: 'Back',
        ),
        title: Text(title),
      ),
      body: SelectionArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last updated ${LegalInfo.lastUpdated}',
                      style: text.bodySmall,
                    ),
                    if (LegalInfo.isDraft) ...[
                      const SizedBox(height: 12),
                      _Note(
                        icon: Icons.edit_note_rounded,
                        color: AppColors.primary,
                        background: AppColors.primaryFixed,
                        text:
                            'Draft for review. The club must approve this '
                            'text before the app is released.',
                      ),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('The short version', style: text.titleMedium),
                          const SizedBox(height: 10),
                          for (final line in summary)
                            _Bullet(line, icon: Icons.check_circle_rounded),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < sections.length; i++)
                      _Section(number: i + 1, section: sections[i]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.number, required this.section});
  final int number;
  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final body = text.bodyMedium?.copyWith(
      color: AppColors.onSurfaceVariant,
      height: 1.55,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text('$number. ${section.title}', style: text.titleMedium),
          ),
          const SizedBox(height: 6),
          for (final p in section.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(p, style: body),
            ),
          for (final b in section.bullets) _Bullet(b),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text, {this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: AppColors.onSurfaceVariant,
      height: 1.5,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: icon != null
                ? Icon(icon, size: 16, color: AppColors.primary)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(5, 5, 5, 0),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({
    required this.icon,
    required this.color,
    required this.background,
    required this.text,
  });
  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
