
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/theme/app_colors.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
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
    _teamAnnouncements =
        preferences['team_announcements'] as bool? ?? true;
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
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change Password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New password',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.length < 8) {
                      return 'Password must be at least 8 characters.';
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
                    border: OutlineInputBorder(),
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
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Update Password'),
            ),
          ],
        );
      },
    );

    if (shouldContinue != true || !mounted) {
      passwordController.dispose();
      confirmController.dispose();
      return;
    }

    setState(() => _changingPassword = true);

    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: passwordController.text),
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

  void _showLegalInformation({
    required String title,
    required String message,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(message),
        ),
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
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Account Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            _sectionTitle('SECURITY'),
            _settingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Change Password',
              subtitle: 'Update your account password',
              trailing: _changingPassword
                  ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : null,
              onTap: _changingPassword ? null : _changePassword,
            ),

            const SizedBox(height: 24),

            _sectionTitle('NOTIFICATION PREFERENCES'),
            if (_savingPreferences)
              const LinearProgressIndicator(minHeight: 2),
            _preferenceTile(
              icon: Icons.sports_basketball_outlined,
              title: 'Game reminders',
              subtitle: 'Receive reminders about upcoming games',
              value: _gameReminders,
              onChanged: (value) =>
                  _savePreferences(gameReminders: value),
            ),
            _preferenceTile(
              icon: Icons.scoreboard_outlined,
              title: 'Match results',
              subtitle: 'Get notified when game results are available',
              value: _matchResults,
              onChanged: (value) =>
                  _savePreferences(matchResults: value),
            ),
            _preferenceTile(
              icon: Icons.campaign_outlined,
              title: 'Team announcements',
              subtitle: 'Important updates from DMV Soldiers',
              value: _teamAnnouncements,
              onChanged: (value) =>
                  _savePreferences(teamAnnouncements: value),
            ),
            _preferenceTile(
              icon: Icons.article_outlined,
              title: 'News and updates',
              subtitle: 'Receive the latest team news',
              value: _newsUpdates,
              onChanged: (value) =>
                  _savePreferences(newsUpdates: value),
            ),

            const SizedBox(height: 24),

            _sectionTitle('PRIVACY & ACCOUNT'),
            _settingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'Read how your information is handled',
              onTap: () => _showLegalInformation(
                title: 'Privacy Policy',
                message:
                'The official DMV Soldiers Privacy Policy must be '
                    'provided by the organisation before this section '
                    'can display its approved legal terms.',
              ),
            ),
            _settingsTile(
              icon: Icons.description_outlined,
              title: 'Terms of Service',
              subtitle: 'Read the application terms',
              onTap: () => _showLegalInformation(
                title: 'Terms of Service',
                message:
                'The official DMV Soldiers Terms of Service must be '
                    'provided by the organisation before this section '
                    'can display its approved legal terms.',
              ),
            ),
            _settingsTile(
              icon: Icons.delete_outline_rounded,
              title: 'Account Deletion',
              subtitle: 'Permanently delete your fan account',
              titleColor: AppColors.primary,
              onTap: _showDeletionInformation,
            ),

            const SizedBox(height: 28),

            Center(
              child: Text(
                'DMV SOLDIERS FAN APP',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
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

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
    Widget? trailing,
    Color? titleColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.outlineVariant),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: AppColors.primary,
                  size: 23,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: titleColor ?? AppColors.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                trailing ??
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.onSurfaceVariant,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _preferenceTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.outlineVariant),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              activeThumbColor: AppColors.primary,
              onChanged: _savingPreferences ? null : onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
