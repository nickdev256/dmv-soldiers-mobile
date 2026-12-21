import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Height of the photo across the top of the password-reset screens.
double authPhotoHeight(BuildContext context) =>
    (MediaQuery.sizeOf(context).height * 0.36).clamp(220.0, 340.0);

/// A team photo for the top of an auth screen: darker at the very top (for
/// the back button and clock) and melting into the page colour at the bottom.
class AuthPhotoHeader extends StatelessWidget {
  const AuthPhotoHeader({
    super.key,
    required this.image,
    this.alignment = Alignment.center,
  });

  final String image;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          image,
          fit: BoxFit.cover,
          alignment: alignment,
          excludeFromSemantics: true,
          cacheWidth:
              (MediaQuery.sizeOf(context).width *
                      MediaQuery.devicePixelRatioOf(context))
                  .round(),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.35, 1],
              colors: [
                Colors.black.withValues(alpha: 0.55),
                Colors.black.withValues(alpha: 0.1),
                AppColors.surface,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
