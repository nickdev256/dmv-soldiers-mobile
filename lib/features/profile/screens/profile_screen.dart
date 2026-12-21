import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../../shared/utils/us_phone.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../shared/widgets/app_version_text.dart';
import '../../../shared/widgets/photo_header.dart';
import '../../../shared/language/app_language.dart';
import '../../../shared/language/language_picker.dart';
import '../../../shared/widgets/press_effect.dart';
import '../../../shared/widgets/settings_list.dart';
import '../../../shared/widgets/rubber_band_loader.dart';

const String _defaultName = 'DMV Soldiers Fan';
const String _avatarBucket = 'fan-avatars';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final ImagePicker _imagePicker = ImagePicker();

  bool _isUploadingPhoto = false;
  bool _isSavingProfile = false;
  bool _isSigningOut = false;

  String? _avatarUrlOverride;

  User? get _currentUser => _supabase.auth.currentUser;

  @override
  void initState() {
    super.initState();
    _avatarUrlOverride = _getAvatarUrl(_currentUser);
  }

  String get _avatarPath {
    final user = _currentUser;
    if (user == null) return '';
    return '${user.id}/avatar';
  }

  String _getFullName(User? user) {
    if (user == null) return _defaultName;

    final metadata = user.userMetadata ?? {};
    final fullName = metadata['full_name']?.toString().trim();

    if (fullName != null && fullName.isNotEmpty) {
      return fullName;
    }

    final firstName = metadata['first_name']?.toString() ?? '';
    final lastName = metadata['last_name']?.toString() ?? '';
    final combined = '$firstName $lastName'.trim();

    return combined.isEmpty ? _defaultName : combined;
  }

  String _getPhoneNumber(User? user) {
    if (user == null) return '';

    final metadata = user.userMetadata ?? {};
    return metadata['phone']?.toString() ?? user.phone ?? '';
  }

  String? _getAvatarUrl(User? user) {
    if (user == null) return null;

    final value = user.userMetadata?['avatar_url']?.toString();

    if (value == null || value.trim().isEmpty) return null;

    return value;
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? Colors.red.shade700 : null,
        ),
      );
  }

  // --------------------------------------------------
  // Profile picture
  // --------------------------------------------------

  Future<void> _pickAndUploadPhoto() async {
    if (_isUploadingPhoto) return;

    final user = _currentUser;

    if (user == null) {
      _showMessage(
        'Please sign in to update your profile picture.',
        isError: true,
      );
      return;
    }

    try {
      final pickedImage = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (pickedImage == null || !mounted) return;

      final extension = pickedImage.path.split('.').last.toLowerCase();
      const allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

      if (!allowedExtensions.contains(extension)) {
        _showMessage('Please select a JPG, PNG or WebP image.', isError: true);
        return;
      }

      final file = File(pickedImage.path);
      final fileSize = await file.length();

      if (fileSize > 5 * 1024 * 1024) {
        _showMessage(
          'Your profile picture must be smaller than 5 MB.',
          isError: true,
        );
        return;
      }

      if (!mounted) return;

      setState(() => _isUploadingPhoto = true);

      final contentType = switch (extension) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };

      final storagePath = _avatarPath;

      await _supabase.storage
          .from(_avatarBucket)
          .upload(
            storagePath,
            file,
            fileOptions: FileOptions(upsert: true, contentType: contentType),
          );

      final publicUrl = _supabase.storage
          .from(_avatarBucket)
          .getPublicUrl(storagePath);

      final updatedAvatarUrl =
          '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';

      await _supabase.auth.updateUser(
        UserAttributes(
          data: {...?user.userMetadata, 'avatar_url': updatedAvatarUrl},
        ),
      );

      if (!mounted) return;

      setState(() {
        _avatarUrlOverride = updatedAvatarUrl;
      });

      _showMessage('Your profile picture has been updated.');
    } on StorageException catch (error) {
      _showMessage(error.message, isError: true);
    } on AuthException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage(
        'Unable to upload your picture. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
      }
    }
  }

  Future<void> _removeProfilePhoto() async {
    if (_isUploadingPhoto) return;

    final user = _currentUser;
    if (user == null) return;

    final shouldRemove = await _confirm(
      context,
      icon: Icons.delete_outline_rounded,
      title: 'Remove profile picture?',
      message: 'Your initials will be displayed instead.',
      confirmLabel: 'Remove',
    );

    if (!shouldRemove || !mounted) return;

    setState(() => _isUploadingPhoto = true);

    try {
      await _supabase.storage.from(_avatarBucket).remove([_avatarPath]);

      await _supabase.auth.updateUser(
        UserAttributes(data: {...?user.userMetadata, 'avatar_url': null}),
      );

      if (!mounted) return;

      setState(() => _avatarUrlOverride = null);

      _showMessage('Your profile picture has been removed.');
    } on StorageException catch (error) {
      _showMessage(error.message, isError: true);
    } on AuthException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage(
        'Unable to remove your picture. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
      }
    }
  }

  void _showPhotoOptions({required bool hasPhoto}) {
    if (_isUploadingPhoto) return;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 6,
                  ),
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primary,
                    size: 25,
                  ),
                  title: Text(
                    hasPhoto ? 'Choose a new photo' : 'Choose a photo',
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickAndUploadPhoto();
                  },
                ),
                if (hasPhoto)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 6,
                    ),
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red.shade700,
                      size: 25,
                    ),
                    title: Text(
                      'Remove photo',
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _removeProfilePhoto();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // Edit profile
  // --------------------------------------------------

  Future<void> _editProfile() async {
    final user = _currentUser;

    if (user == null || _isSavingProfile) return;

    final currentName = _getFullName(user);

    final result = await showDialog<({String name, String phone})>(
      context: context,
      builder: (_) => _EditProfileDialog(
        initialName: currentName == _defaultName ? '' : currentName,
        initialPhone: _getPhoneNumber(user),
      ),
    );

    if (result == null || !mounted) return;

    setState(() => _isSavingProfile = true);

    try {
      await _supabase.auth.updateUser(
        UserAttributes(
          data: {
            ...?user.userMetadata,
            'full_name': result.name,
            'phone': result.phone,
          },
        ),
      );

      if (!mounted) return;

      setState(() {});
      _showMessage('Your profile has been updated.');
    } on AuthException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage(
        'Unable to update your profile. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingProfile = false);
      }
    }
  }

  // --------------------------------------------------
  // Sign out
  // --------------------------------------------------

  Future<void> _signOut() async {
    if (_isSigningOut) return;

    final shouldSignOut = await _confirm(
      context,
      icon: Icons.logout_rounded,
      title: 'Sign out?',
      message:
          'You will need to sign in again to see your team, schedule and updates.',
      confirmLabel: 'Sign out',
    );

    if (!shouldSignOut || !mounted) return;

    setState(() => _isSigningOut = true);

    try {
      await _supabase.auth.signOut();

      if (!mounted) return;

      context.go(Routes.signIn);
    } on AuthException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage('Unable to sign out. Please try again.', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  // --------------------------------------------------
  // Main screen
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final user = _currentUser;
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 52,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Please sign in to view your profile.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.go(Routes.signIn),
                    child: const Text('Sign in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final fullName = _getFullName(user);
    final email = user.email ?? '';
    final phone = _getPhoneNumber(user);
    final avatarUrl = _avatarUrlOverride ?? '';
    final hasPhoto = avatarUrl.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Profile'),
      ),
      body: ListView(
        key: const PageStorageKey<String>('profile-scroll'),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ProfileHeaderCard(
                    fullName: fullName,
                    email: email,
                    avatarUrl: avatarUrl,
                    isUploading: _isUploadingPhoto,
                    onTapAvatar: () => _showPhotoOptions(hasPhoto: hasPhoto),
                    onEdit: _isSavingProfile ? null : _editProfile,
                  ),
                  const SizedBox(height: 28),
                  SettingsGroup(
                    title: 'Personal info',
                    children: [
                      SettingsRow(
                        icon: Icons.person_outline_rounded,
                        title: 'Name',
                        value: fullName,
                        // Display only: "Edit profile" is the one way to
                        // change these details.
                        loading: _isSavingProfile,
                      ),
                      SettingsRow(
                        icon: Icons.email_outlined,
                        title: 'Email',
                        value: email.isEmpty ? 'Not provided' : email,
                      ),
                      SettingsRow(
                        icon: Icons.phone_outlined,
                        title: 'Phone',
                        value: phone.isEmpty
                            ? 'Not added'
                            : UsPhone.display(phone),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Preferences',
                    children: [
                      ValueListenableBuilder<ThemeMode>(
                        valueListenable: themeController,
                        builder: (context, mode, _) => SettingsRow(
                          icon: Icons.contrast_rounded,
                          title: 'Appearance',
                          value: switch (mode) {
                            ThemeMode.system => 'Automatic',
                            ThemeMode.light => 'Light',
                            ThemeMode.dark => 'Dark',
                          },
                          onTap: () => context.push(Routes.accountSettings),
                        ),
                      ),
                      SettingsRow(
                        icon: Icons.notifications_none_rounded,
                        title: 'Notifications',
                        onTap: () => context.push(Routes.notifications),
                      ),
                      SettingsRow(
                        icon: Icons.manage_accounts_outlined,
                        title: 'Account settings',
                        subtitle: 'Password, alerts, delete account',
                        onTap: () => context.push(Routes.accountSettings),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'General',
                    children: [
                      ValueListenableBuilder<String>(
                        valueListenable: languageController,
                        builder: (context, language, _) => SettingsRow(
                          icon: Icons.translate_rounded,
                          title: 'Language',
                          value: language,
                          onTap: () => showLanguagePicker(context),
                        ),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Team',
                    children: [
                      SettingsRow(
                        icon: Icons.question_answer_outlined,
                        title: 'Ask the Coach',
                        onTap: () => context.push(Routes.askCoach),
                      ),
                      SettingsRow(
                        icon: Icons.handshake_outlined,
                        title: 'Our partners',
                        onTap: () => context.push(Routes.sponsors),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Legal',
                    children: [
                      SettingsRow(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy Policy',
                        onTap: () => context.push(Routes.privacy),
                      ),
                      SettingsRow(
                        icon: Icons.description_outlined,
                        title: 'Terms of Service',
                        onTap: () => context.push(Routes.terms),
                      ),
                    ],
                  ),
                  // Sign out: a centred button that sinks in and springs
                  // back when pressed.
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: PressEffect(
                        enabled: !_isSigningOut,
                        child: SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: _isSigningOut ? null : _signOut,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              disabledForegroundColor: AppColors.error,
                              backgroundColor: AppColors.errorContainer
                                  .withValues(alpha: 0.35),
                              side: BorderSide(
                                color: AppColors.error.withValues(alpha: 0.5),
                              ),
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            icon: _isSigningOut
                                ? SizedBox(
                                    width: 27,
                                    height: 18,
                                    child: RubberBandLoader(
                                      color: AppColors.error,
                                    ),
                                  )
                                : const Icon(Icons.logout_rounded, size: 20),
                            label: Text(
                              _isSigningOut ? 'Signing out…' : 'Sign out',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'DMV Soldiers · Official Fan App',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  AppVersionText(style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// Confirmation dialog
// --------------------------------------------------

Future<bool> _confirm(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);

      return AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: Icon(icon, color: AppColors.primary, size: 32),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );

  return result == true;
}

// --------------------------------------------------
// Edit profile dialog
// --------------------------------------------------

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.initialName,
    required this.initialPhone,
  });

  final String initialName;
  final String initialPhone;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController = TextEditingController(
    text: widget.initialName,
  );

  late final TextEditingController _phoneController = TextEditingController(
    text: UsPhone.display(widget.initialPhone),
  );

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.pop(context, (
      name: _nameController.text.trim(),
      // Saved as +1XXXXXXXXXX so sign-in by phone matches.
      phone:
          UsPhone.toE164(_phoneController.text) ?? _phoneController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Edit Profile', style: theme.textTheme.titleLarge),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your full name.';
                  }

                  if (value.trim().length < 2) {
                    return 'Please enter a valid name.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                inputFormatters: const [UsPhoneInputFormatter()],
                autofillHints: const [AutofillHints.telephoneNumberNational],
                onFieldSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: UsPhone.example,
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (phone.isEmpty || UsPhone.isValid(phone)) return null;
                  return 'Enter a valid US number, e.g. ${UsPhone.example}';
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 22),
          ),
          child: const Text('Save Changes'),
        ),
      ],
    );
  }
}

// --------------------------------------------------
// Profile header
// --------------------------------------------------

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();

  if (parts.isEmpty) return '';
  if (parts.length == 1) return parts.first[0].toUpperCase();

  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.fullName,
    required this.email,
    required this.avatarUrl,
    required this.isUploading,
    required this.onTapAvatar,
    required this.onEdit,
  });

  final String fullName;
  final String email;
  final String avatarUrl;
  final bool isUploading;
  final VoidCallback onTapAvatar;
  final VoidCallback? onEdit;

  static const _navy = Color(0xFF12283D);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final initials = _initials(fullName);

    Widget fallback() => Center(
      child: initials.isNotEmpty && fullName != _defaultName
          ? Text(
              initials,
              style: text.headlineLarge?.copyWith(color: Colors.white),
            )
          : const Icon(Icons.person_rounded, size: 44, color: Colors.white),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF7A2A10),
        // Basketball leather, darkened so the white name and email read.
        image: DecorationImage(
          image: const AssetImage(TeamPhotos.ballTexture),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: 0.4),
            BlendMode.srcATop,
          ),
        ),
      ),
      child: Column(
        children: [
          Semantics(
            button: true,
            label: avatarUrl.isEmpty
                ? 'Add a profile picture'
                : 'Change or remove profile picture',
            child: GestureDetector(
              onTap: onTapAvatar,
              child: SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryContainer,
                              const Color(0xFF8CBDE3),
                            ],
                          ),
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: _navy,
                          ),
                          child: ClipOval(
                            child: avatarUrl.isEmpty
                                ? fallback()
                                : SkeletonNetworkImage(
                                    avatarUrl,
                                    circle: true,
                                    errorBuilder: (_, _, _) => fallback(),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    if (isUploading)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.55),
                          ),
                          child: const Center(
                            child: SizedBox(
                              height: 26,
                              width: 39,
                              child: RubberBandLoader(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryContainer,
                          border: Border.all(color: _navy, width: 3),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            fullName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.headlineMedium?.copyWith(color: Colors.white),
          ),
          if (email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              email,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'SOLDIER NATION MEMBER',
              style: text.labelSmall?.copyWith(
                color: const Color(0xFFFFB27A),
                letterSpacing: 1.3,
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Sinks in when pressed and springs back when let go.
          PressEffect(
            enabled: onEdit != null,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit profile'),
            ),
          ),
        ],
      ),
    );
  }
}
