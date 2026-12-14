
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';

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
        _showMessage(
          'Please select a JPG, PNG or WebP image.',
          isError: true,
        );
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

      await _supabase.storage.from(_avatarBucket).upload(
        storagePath,
        file,
        fileOptions: FileOptions(
          upsert: true,
          contentType: contentType,
        ),
      );

      final publicUrl = _supabase.storage
          .from(_avatarBucket)
          .getPublicUrl(storagePath);

      final updatedAvatarUrl =
          '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';

      await _supabase.auth.updateUser(
        UserAttributes(
          data: {
            ...?user.userMetadata,
            'avatar_url': updatedAvatarUrl,
          },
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
      await _supabase.storage
          .from(_avatarBucket)
          .remove([_avatarPath]);

      await _supabase.auth.updateUser(
        UserAttributes(
          data: {
            ...?user.userMetadata,
            'avatar_url': null,
          },
        ),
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
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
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
                  leading: const Icon(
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
      _showMessage(
        'Unable to sign out. Please try again.',
        isError: true,
      );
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
                  const Icon(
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
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Profile'),
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        titleTextStyle: theme.textTheme.titleLarge?.copyWith(
          color: AppColors.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),

      // Only this page's body scrolls.
      // The bottom navigation remains outside the scroll view.
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;
            final contentWidth = isWide ? 960.0 : 560.0;

            final profileHeader = _ProfileHeaderCard(
              fullName: fullName,
              email: email,
              avatarUrl: avatarUrl,
              isUploading: _isUploadingPhoto,
              onTapAvatar: () => _showPhotoOptions(
                hasPhoto: hasPhoto,
              ),
            );

            final personalInformation = _InfoCard(
              rows: [
                _InfoRowData(
                  icon: Icons.person_outline_rounded,
                  label: 'Full Name',
                  value: fullName,
                ),
                _InfoRowData(
                  icon: Icons.email_outlined,
                  label: 'Email Address',
                  value: email.isEmpty ? 'Not provided' : email,
                ),
                _InfoRowData(
                  icon: Icons.phone_outlined,
                  label: 'Phone Number',
                  value: phone.isEmpty ? 'Not provided' : phone,
                ),
              ],
            );

            final accountActions = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ActionTile(
                  icon: Icons.edit_outlined,
                  title: 'Edit Profile',
                  subtitle: 'Update your personal information',
                  onTap: _isSavingProfile ? null : _editProfile,
                  loading: _isSavingProfile,
                ),
                _ActionTile(
                  icon: Icons.settings_outlined,
                  title: 'Account Settings',
                  subtitle: 'Manage your account preferences',
                  onTap: () => context.push(Routes.accountSettings),
                ),
                _ActionTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle: 'Manage your notification preferences',
                  onTap: () => context.push(Routes.notifications),
                ),
              ],
            );

            final signOutButton = SizedBox(
              height: 58,
              child: OutlinedButton.icon(
                onPressed: _isSigningOut ? null : _signOut,
                icon: _isSigningOut
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.red,
                  ),
                )
                    : const Icon(Icons.logout_rounded, size: 20),
                label: Text(
                  _isSigningOut ? 'Signing out...' : 'Sign Out',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(
                    color: Colors.red.withValues(alpha: 0.45),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            );

            return SingleChildScrollView(
              key: const PageStorageKey<String>('profile-scroll'),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: contentWidth,
                  ),
                  child: isWide
                      ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                          children: [
                            profileHeader,
                            const SizedBox(height: 32),
                            const _SectionHeading(
                              title: 'Personal Information',
                              subtitle: 'Your account details',
                            ),
                            const SizedBox(height: 18),
                            personalInformation,
                          ],
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                          children: [
                            const _SectionHeading(
                              title: 'Account',
                              subtitle:
                              'Manage your DMV Soldiers account',
                            ),
                            const SizedBox(height: 18),
                            accountActions,
                            const SizedBox(height: 20),
                            signOutButton,
                          ],
                        ),
                      ),
                    ],
                  )
                      : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      profileHeader,
                      const SizedBox(height: 36),
                      const _SectionHeading(
                        title: 'Personal Information',
                        subtitle: 'Your account details',
                      ),
                      const SizedBox(height: 18),
                      personalInformation,
                      const SizedBox(height: 36),
                      const _SectionHeading(
                        title: 'Account',
                        subtitle:
                        'Manage your DMV Soldiers account',
                      ),
                      const SizedBox(height: 18),
                      accountActions,
                      const SizedBox(height: 16),
                      signOutButton,
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const _ProfileBottomNav(),
    );
  }
}

// --------------------------------------------------
// Section heading
// --------------------------------------------------

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        icon: Icon(
          icon,
          color: AppColors.primary,
          size: 32,
        ),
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
  State<_EditProfileDialog> createState() =>
      _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController =
  TextEditingController(text: widget.initialName);

  late final TextEditingController _phoneController =
  TextEditingController(text: widget.initialPhone);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.pop(
      context,
      (
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        'Edit Profile',
        style: theme.textTheme.titleLarge,
      ),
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
                onFieldSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: '+256...',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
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
  });

  final String fullName;
  final String email;
  final String avatarUrl;
  final bool isUploading;
  final VoidCallback onTapAvatar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = _initials(fullName);

    Widget fallback() {
      return Center(
        child: initials.isNotEmpty && fullName != _defaultName
            ? Text(
          initials,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        )
            : const Icon(
          Icons.person_rounded,
          size: 38,
          color: Colors.white,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: const Color(0xFF18232E),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onTapAvatar,
                child: Semantics(
                  button: true,
                  label: 'Change profile picture',
                  child: SizedBox(
                    width: 92,
                    height: 92,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary,
                            ),
                            child: ClipOval(
                              child: avatarUrl.isEmpty
                                  ? fallback()
                                  : Image.network(
                                avatarUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    fallback(),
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
                                  height: 25,
                                  width: 25,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFF18232E),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        email,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Divider(
            color: Colors.white.withValues(alpha: 0.18),
            height: 1,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                color: AppColors.primaryContainer,
                size: 18,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  avatarUrl.isEmpty
                      ? 'Add a profile picture (optional)'
                      : 'Tap your picture to change or remove it',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// Personal information card
// --------------------------------------------------

class _InfoRowData {
  const _InfoRowData({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<_InfoRowData> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                indent: 20,
                endIndent: 20,
                color: AppColors.outlineVariant.withValues(alpha: 0.65),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 22,
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE5D6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      rows[index].icon,
                      color: AppColors.primary,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rows[index].label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          rows[index].value,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// --------------------------------------------------
// Account action tile
// --------------------------------------------------

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 22,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.outlineVariant),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE5D6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (loading)
                  const SizedBox(
                    height: 21,
                    width: 21,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 17,
                    color: AppColors.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// Bottom navigation
// --------------------------------------------------

class _ProfileBottomNav extends StatelessWidget {
  const _ProfileBottomNav();

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature will be available soon.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _onSelected(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(Routes.home);
        break;
      case 1:
        _comingSoon(context, 'Games');
        break;
      case 2:
        _comingSoon(context, 'News');
        break;
      case 3:
        context.go(Routes.roster);
        break;
      case 4:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          height: 72,
          indicatorColor: const Color(0xFFFFE5D6),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);

            return IconThemeData(
              size: 26,
              color: selected
                  ? AppColors.primary
                  : AppColors.onSurfaceVariant,
            );
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);

            return theme.textTheme.labelMedium?.copyWith(
              color: selected
                  ? AppColors.primary
                  : AppColors.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: 4,
          onDestinationSelected: (index) {
            _onSelected(context, index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.sports_basketball_outlined),
              selectedIcon: Icon(Icons.sports_basketball),
              label: 'Games',
            ),
            NavigationDestination(
              icon: Icon(Icons.article_outlined),
              selectedIcon: Icon(Icons.article),
              label: 'News',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups),
              label: 'Team',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
