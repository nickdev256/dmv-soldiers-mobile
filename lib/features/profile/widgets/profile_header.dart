
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

class ProfileHeader extends StatelessWidget {
  final String fullName;
  final String email;
  final String? avatarUrl;
  final VoidCallback? onChangePhoto;
  final VoidCallback? onRemovePhoto;
  final bool isUploading;

  const ProfileHeader({
    super.key,
    required this.fullName,
    required this.email,
    this.avatarUrl,
    this.onChangePhoto,
    this.onRemovePhoto,
    this.isUploading = false,
  });

  String get _initials {
    final name = fullName.trim();

    if (name.isEmpty || name == 'DMV Soldiers Fan') {
      return 'F';
    }

    final parts = name.split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Widget _buildInitials() {
    return Container(
      width: 96,
      height: 96,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        _initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 30,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.onSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipOval(
                child: hasAvatar
                    ? Image.network(
                  avatarUrl!,
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildInitials();
                  },
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return _buildInitials();
                  },
                )
                    : _buildInitials(),
              ),

              // Photo upload is optional.
              Positioned(
                right: -3,
                bottom: -3,
                child: Material(
                  color: AppColors.primaryContainer,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: isUploading ? null : onChangePhoto,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Center(
                        child: isUploading
                            ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(
                          Icons.camera_alt_outlined,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          TextButton(
            onPressed: isUploading ? null : onChangePhoto,
            child: Text(
              isUploading
                  ? 'Uploading photo...'
                  : hasAvatar
                  ? 'Change profile photo'
                  : 'Add profile photo (Optional)',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          if (hasAvatar && onRemovePhoto != null)
            TextButton(
              onPressed: isUploading ? null : onRemovePhoto,
              child: const Text(
                'Remove photo',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ),

          const SizedBox(height: 8),

          Text(
            fullName.isEmpty ? 'DMV Soldiers Fan' : fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            email,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.primaryContainer,
                  size: 15,
                ),
                SizedBox(width: 7),
                Text(
                  'DMV SOLDIERS FAN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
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
