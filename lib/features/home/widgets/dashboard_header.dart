
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  String _getFanName() {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) return 'Fan';

    final metadata = user.userMetadata ?? {};

    final fullName = metadata['full_name']?.toString().trim();

    if (fullName != null && fullName.isNotEmpty) {
      return fullName.split(' ').first;
    }

    final firstName = metadata['first_name']?.toString().trim();

    if (firstName != null && firstName.isNotEmpty) {
      return firstName;
    }

    final email = user.email;

    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }

    return 'Fan';
  }

  @override
  Widget build(BuildContext context) {
    final fanName = _getFanName();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shield_outlined,
                color: Colors.white,
                size: 30,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DMV SOLDIERS',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        height: 6,
                        width: 6,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'OFFICIAL FAN APP',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.outlineVariant,
                ),
              ),
              child: IconButton(
                tooltip: 'Notifications',
                onPressed: () {
                  context.push(Routes.notifications);
                },
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.onSurface,
                  size: 25,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        Text(
          'WELCOME BACK,',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.3,
          ),
        ),

        const SizedBox(height: 4),

        Row(
          children: [
            Expanded(
              child: Text(
                '$fanName!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.waving_hand_rounded,
              color: AppColors.primary,
              size: 23,
            ),
          ],
        ),

        const SizedBox(height: 5),

        Text(
          'Stay connected. Back the Soldiers. Be part of the journey.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
