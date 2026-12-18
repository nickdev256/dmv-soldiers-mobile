import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../shared/widgets/settings_list.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _changingPassword = false;
  bool _savingPreferences = false;

  bool _gameReminders = true;
  bool _matchResults = true;
  bool _teamAnnouncements = true;
  bool _newsUpdates = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  void _loadPreferences() {
    final metadata = _supabase.auth.currentUser?.userMetadata ?? {};
    final preferences =
        metadata['notification_preferences'] as Map<String, dynamic>? ?? {};

    _gameReminders = preferences['game_reminders'] as bool? ?? true;
    _matchResults = preferences['match_results'] as bool? ?? true;
    _teamAnnouncements = preferences['team_announcements'] as bool? ?? true;
    _newsUpdates = preferences['news_updates'] as bool? ?? true;
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.primary : null,
      ),
    );
  }

  // --------------------------------------------------
  // Password
  // --------------------------------------------------

  Future<void> _changePassword() async {
    final currentController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current password',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter your current password.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'New password'),
                  validator: (value) {
                    if (value == null || value.length < 8) {
                      return 'Password must be at least 8 characters.';
                    }
                    if (value == currentController.text) {
                      return 'Choose a password different from the current one.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: confirmController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm new password',
                  ),
                  validator: (value) {
                    if (value != passwordController.text) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, true);
                }
              },
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              child: const Text('Update password'),
            ),
          ],
        );
      },
    );

    if (shouldContinue != true || !mounted) {
      currentController.dispose();
      passwordController.dispose();
      confirmController.dispose();
      return;
    }

    setState(() => _changingPassword = true);

    try {
      // Check the current password first by signing in with it again.
      final user = _supabase.auth.currentUser;
      final email = user?.email;
      final phone = user?.phone;
      final hasEmail = email != null && email.isNotEmpty;

      if (!hasEmail && (phone == null || phone.isEmpty)) {
        _showMessage(
          'Unable to verify your account. Please sign in again.',
          isError: true,
        );
        return;
      }

      try {
        await _supabase.auth.signInWithPassword(
          email: hasEmail ? email : null,
          // Supabase stores phone numbers without the leading +.
          phone: hasEmail
              ? null
              : (phone!.startsWith('+') ? phone : '+$phone'),
          password: currentController.text,
        );
      } on AuthException {
        _showMessage('Your current password is incorrect.', isError: true);
        return;
      }

      await _supabase.auth.updateUser(
        UserAttributes(
          password: passwordController.text,
          currentPassword: currentController.text,
        ),
      );

      if (!mounted) return;

      _showMessage('Your password has been updated successfully.');
    } on AuthException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (_) {
      _showMessage(
        'Unable to update password. Please try again.',
        isError: true,
      );
    } finally {
      currentController.dispose();
      passwordController.dispose();
      confirmController.dispose();

      if (mounted) {
        setState(() => _changingPassword = false);
      }
    }
  }

  // --------------------------------------------------
  // Notification preferences
  // --------------------------------------------------

  Future<void> _savePreferences({
    bool? gameReminders,
    bool? matchResults,
    bool? teamAnnouncements,
    bool? newsUpdates,
  }) async {
    if (_savingPreferences) return;

    final previous = {
      'game_reminders': _gameReminders,
      'match_results': _matchResults,
      'team_announcements': _teamAnnouncements,
      'news_updates': _newsUpdates,
    };

    setState(() {
      if (gameReminders != null) _gameReminders = gameReminders;
      if (matchResults != null) _matchResults = matchResults;
      if (teamAnnouncements != null) {
        _teamAnnouncements = teamAnnouncements;
      }
      if (newsUpdates != null) _newsUpdates = newsUpdates;
      _savingPreferences = true;
    });

    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        throw const AuthException('Please sign in again.');
      }

      await _supabase.auth.updateUser(
        UserAttributes(
          data: {
            ...?user.userMetadata,
            'notification_preferences': {
              'game_reminders': _gameReminders,
              'match_results': _matchResults,
              'team_announcements': _teamAnnouncements,
              'news_updates': _newsUpdates,
            },
          },
        ),
      );

      if (!mounted) return;

      _showMessage('Notification preferences saved.');
    } on AuthException catch (error) {
      if (!mounted) return;

      setState(() {
        _gameReminders = previous['game_reminders']!;
        _matchResults = previous['match_results']!;
        _teamAnnouncements = previous['team_announcements']!;
        _newsUpdates = previous['news_updates']!;
      });

      _showMessage(error.message, isError: true);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _gameReminders = previous['game_reminders']!;
        _matchResults = previous['match_results']!;
        _teamAnnouncements = previous['team_announcements']!;
        _newsUpdates = previous['news_updates']!;
      });

      _showMessage(
        'Unable to save preferences. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _savingPreferences = false);
      }
    }
  }

  // --------------------------------------------------
  // Legal information
  // --------------------------------------------------

  void _showLegalInformation({required String title, required String message}) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // Main screen
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _groupTitle('Appearance'),
                  const _AppearancePicker(),
                  const SizedBox(height: 14),
                  SettingsGroup(
                    title: 'Security',
                    children: [
                      SettingsRow(
                        icon: Icons.lock_outline_rounded,
                        title: 'Change password',
                        subtitle: 'Set a new password for your account',
                        loading: _changingPassword,
                        onTap: _changePassword,
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Game-day alerts',
                    footer: _savingPreferences
                        ? 'Saving…'
                        : 'Choose what DMV Soldiers can notify you about.',
                    children: [
                      _alertRow(
                        icon: Icons.sports_basketball_outlined,
                        title: 'Game reminders',
                        value: _gameReminders,
                        onChanged: (v) => _savePreferences(gameReminders: v),
                      ),
                      _alertRow(
                        icon: Icons.scoreboard_outlined,
                        title: 'Final scores',
                        value: _matchResults,
                        onChanged: (v) => _savePreferences(matchResults: v),
                      ),
                      _alertRow(
                        icon: Icons.campaign_outlined,
                        title: 'Team announcements',
                        value: _teamAnnouncements,
                        onChanged: (v) =>
                            _savePreferences(teamAnnouncements: v),
                      ),
                      _alertRow(
                        icon: Icons.article_outlined,
                        title: 'News and updates',
                        value: _newsUpdates,
                        onChanged: (v) => _savePreferences(newsUpdates: v),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Danger zone',
                    footer:
                        'Deleting your account removes your profile and '
                        'personal data. This cannot be undone.',
                    children: [
                      SettingsRow(
                        icon: Icons.delete_outline_rounded,
                        title: 'Delete account',
                        destructive: true,
                        onTap: _showDeletionInformation,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupTitle(String title) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _alertRow({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return MergeSemantics(
      child: SettingsRow(
        icon: icon,
        title: title,
        onTap: _savingPreferences ? null : () => onChanged(!value),
        trailing: Switch.adaptive(
          value: value,
          activeTrackColor: AppColors.primaryContainer,
          onChanged: _savingPreferences ? null : onChanged,
        ),
      ),
    );
  }

  void _showDeletionInformation() {
    _showLegalInformation(
      title: 'Account Deletion',
      message:
          'Account deletion must be processed securely by the DMV '
          'Soldiers backend. The app must verify the signed-in user '
          'and remove their authentication account and associated '
          'personal data. This operation has not yet been connected '
          'to a secure backend function.',
    );
  }
}

/// Lets the fan pick the look: follow the phone, always light, or always
/// dark. The change shows straight away and is remembered.
class _AppearancePicker extends StatelessWidget {
  const _AppearancePicker();

  static const _options = [
    (ThemeMode.system, Icons.brightness_auto_outlined, 'Automatic'),
    (ThemeMode.light, Icons.light_mode_outlined, 'Light'),
    (ThemeMode.dark, Icons.dark_mode_outlined, 'Dark'),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, current, _) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            border: Border.all(color: AppColors.outlineVariant),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (final (mode, icon, label) in _options)
                    Expanded(
                      child: _AppearanceOption(
                        icon: icon,
                        label: label,
                        selected: current == mode,
                        onTap: () => themeController.setMode(mode),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
                child: Text(
                  current == ThemeMode.system
                      ? 'Matches your phone: light by day, dark at night.'
                      : current == ThemeMode.dark
                      ? 'Easy on the eyes at night and in the arena.'
                      : 'Bright and clear in daylight.',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label theme',
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.primaryFixed : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? AppColors.onSurface : color,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
