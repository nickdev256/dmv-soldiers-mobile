import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import 'app_language.dart';

/// Opens the language list: a search box, English pinned at the top as
/// the main language, then every other official language A to Z.
Future<void> showLanguagePicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => const FractionallySizedBox(
      heightFactor: 0.88,
      child: _LanguagePicker(),
    ),
  );
}

class _LanguagePicker extends StatefulWidget {
  const _LanguagePicker();

  @override
  State<_LanguagePicker> createState() => _LanguagePickerState();
}

class _LanguagePickerState extends State<_LanguagePicker> {
  String _query = '';

  bool _matches(AppLanguage language) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return language.name.toLowerCase().contains(q) ||
        language.nativeName.toLowerCase().contains(q);
  }

  void _pick(AppLanguage language) {
    languageController.select(language.name);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    if (language.name == englishLanguage.name) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${language.name} saved. The app will switch once it is '
            'translated; until then it stays in English.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final others = worldLanguages.where(_matches).toList();
    final showEnglish = _matches(englishLanguage);

    return ValueListenableBuilder<String>(
      valueListenable: languageController,
      builder: (context, selected, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text(
              'Language',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search languages',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (showEnglish) ...[
                  const _SectionLabel('Main language'),
                  _LanguageTile(
                    language: englishLanguage,
                    selected: selected == englishLanguage.name,
                    badge: 'Default',
                    onTap: () => _pick(englishLanguage),
                  ),
                ],
                if (others.isNotEmpty) const _SectionLabel('All languages'),
                for (final language in others)
                  _LanguageTile(
                    language: language,
                    selected: selected == language.name,
                    onTap: () => _pick(language),
                  ),
                if (!showEnglish && others.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'No language matches "${_query.trim()}".',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 6),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showNative = language.nativeName != language.name;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      selected: selected,
      onTap: onTap,
      title: Row(
        children: [
          Flexible(
            child: Text(
              language.name,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badge!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: showNative
          ? Text(
              language.nativeName,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            )
          : null,
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: AppColors.primary)
          : null,
    );
  }
}
