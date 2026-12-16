import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';

/// Team photos bundled with the app.
abstract final class TeamPhotos {
  static const dunk = 'assets/images/action_dunk.jpg';
  static const huddleDark = 'assets/images/team_huddle_dark.jpg';
  static const coachHuddle = 'assets/images/onboarding_2.jpg';
  static const fans = 'assets/images/fans_stands.jpg';
  static const teamPartners = 'assets/images/team_partners.jpg';
  static const gameBall = 'assets/images/game_ball.jpg';
  static const ballOnCourt = 'assets/images/ball_court.jpg';
  static const ballInHands = 'assets/images/ball_hands.jpg';
  static const ballTexture = 'assets/images/ball_texture.jpg';
  static const ballSpotlight = 'assets/images/ball_spotlight.jpg';
}

/// A photo with a dark fade so white text on top is always readable.
class PhotoBackdrop extends StatelessWidget {
  const PhotoBackdrop({
    super.key,
    required this.image,
    this.alignment = Alignment.center,
    this.fadeStart = 0.0,
    this.strength = 0.85,
    this.topAlpha = 0.25,
  });

  final String image;
  final Alignment alignment;

  /// Where (0 top – 1 bottom) the dark fade begins.
  final double fadeStart;

  /// How dark the bottom gets (0–1).
  final double strength;

  /// How dark the top is (0–1).
  final double topAlpha;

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
              stops: [fadeStart, 1],
              colors: [
                const Color(0xFF05080D).withValues(alpha: topAlpha),
                const Color(0xFF05080D).withValues(alpha: strength),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Page top with a team photo, a big title and an optional tab bar
/// underneath. Use as a Scaffold's appBar.
class PhotoHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const PhotoHeaderBar({
    super.key,
    required this.image,
    required this.title,
    this.subtitle,
    this.alignment = Alignment.center,
    this.bottom,
  });

  static const double photoHeight = 132;

  final String image;
  final String title;
  final String? subtitle;
  final Alignment alignment;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(photoHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: AppColors.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: photoHeight + top,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PhotoBackdrop(
                    image: image,
                    alignment: alignment,
                    strength: 0.9,
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.headlineLarge?.copyWith(
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (bottom != null) bottom!,
          ],
        ),
      ),
    );
  }
}

/// Rounded card with a team photo behind its content.
class PhotoCard extends StatelessWidget {
  const PhotoCard({
    super.key,
    required this.image,
    required this.child,
    this.alignment = Alignment.center,
    this.minHeight = 180,
  });

  final String image;
  final Widget child;
  final Alignment alignment;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Stack(
          alignment: AlignmentDirectional.bottomStart,
          children: [
            Positioned.fill(
              child: PhotoBackdrop(
                image: image,
                alignment: alignment,
                strength: 0.92,
                topAlpha: 0.4,
              ),
            ),
            Padding(padding: const EdgeInsets.all(22), child: child),
          ],
        ),
      ),
    );
  }
}
