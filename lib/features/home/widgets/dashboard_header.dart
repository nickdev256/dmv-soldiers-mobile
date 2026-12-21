import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/logo_flight.dart';

/// Home's top bar: team logo and name on the left, notifications bell on
/// the right.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  /// The signed-in fan's first name, or "Fan" if unknown.
  static String fanFirstName() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return 'Fan';

    final metadata = user.userMetadata ?? {};

    final fullName = metadata['full_name']?.toString().trim();
    if (fullName != null && fullName.isNotEmpty) {
      return fullName.split(' ').first;
    }

    final firstName = metadata['first_name']?.toString().trim();
    if (firstName != null && firstName.isNotEmpty) return firstName;

    final email = user.email;
    if (email != null && email.contains('@')) return email.split('@').first;

    return 'Fan';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final logoSize = 44.0;

    return Row(
      children: [
        Semantics(
          label: 'DMV Soldiers logo',
          image: true,
          // Hidden while the launch logo is flying in to take its place.
          child: ValueListenableBuilder<bool>(
            valueListenable: LogoFlight.flying,
            builder: (context, flying, child) =>
                Opacity(opacity: flying ? 0 : 1, child: child),
            child: Image.asset(
              LogoFlight.asset,
              key: LogoFlight.headerLogoKey,
              width: logoSize,
              height: logoSize,
              cacheWidth: (logoSize * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'DMV SOLDIERS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.headlineSmall?.copyWith(letterSpacing: 1.2),
              ),
              Text(
                'Official Fan App',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => context.push(Routes.notifications),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surfaceContainerLowest,
            side: BorderSide(color: AppColors.outlineVariant),
            fixedSize: const Size(46, 46),
          ),
          icon: Icon(
            Icons.notifications_none_rounded,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}
