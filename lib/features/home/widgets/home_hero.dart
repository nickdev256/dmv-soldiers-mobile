import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/router.dart';
import 'dashboard_header.dart';

/// Big team photo at the top of Home with a personal welcome.
///
/// The photo always has a dark fade under the text, so it reads the same
/// in the light and dark themes.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 360;
    final name = DashboardHeader.fanFirstName();

    // Photo shape by default; grows taller if large text needs the room.
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxWidth / (compact ? 0.8 : 0.92),
          ),
          child: Stack(
            alignment: AlignmentDirectional.bottomStart,
            children: [
              Positioned.fill(
                child: _HeroSlideshow(
                  cacheWidth: (width * MediaQuery.devicePixelRatioOf(context))
                      .round()
                      .clamp(1, 1080),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, 0.3, 0.62, 1],
                      colors: [
                        Color(0x26000000),
                        Color(0x00000000),
                        Color(0xB3060A10),
                        Color(0xF5060A10),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(compact ? 18 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'WELCOME BACK, ${name.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(
                        color: const Color(0xFFFFB27A),
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'ONE TEAM.\nONE MISSION.',
                      style: text.displayLarge?.copyWith(
                        color: Colors.white,
                        fontSize: compact ? 32 : 38,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Follow every game, every player, every moment.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => openRoute(context, Routes.roster),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0A0E15),
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                      ),
                      icon: const Icon(Icons.groups_rounded, size: 20),
                      label: const Text('Meet the Team'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPhoto {
  const _HeroPhoto(this.asset, this.alignment, this.label);
  final String asset;
  final Alignment alignment;
  final String label;
}

/// Team photos that slowly cross-fade, each drifting in a touch while
/// it is on screen. Stays on the first photo when the phone asks for
/// reduced motion.
class _HeroSlideshow extends StatefulWidget {
  const _HeroSlideshow({required this.cacheWidth});

  final int cacheWidth;

  static const photos = [
    _HeroPhoto(
      'assets/images/onboarding_2.jpg',
      Alignment(-0.1, -0.3),
      'DMV Soldiers players listening to the coach',
    ),
    _HeroPhoto(
      'assets/images/action_layup.jpg',
      Alignment(0.05, -0.75),
      'A DMV Soldiers player going up for a lay-up',
    ),
  ];

  static const hold = Duration(seconds: 6);
  static const fade = Duration(milliseconds: 1600);

  @override
  State<_HeroSlideshow> createState() => _HeroSlideshowState();
}

class _HeroSlideshowState extends State<_HeroSlideshow> {
  int _index = 0;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final p in _HeroSlideshow.photos) {
      precacheImage(
        ResizeImage(AssetImage(p.asset), width: widget.cacheWidth),
        context,
      );
    }
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(_HeroSlideshow.hold, (_) {
        if (mounted) {
          setState(() => _index = (_index + 1) % _HeroSlideshow.photos.length);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photo = _HeroSlideshow.photos[_index];
    final still = MediaQuery.disableAnimationsOf(context);
    final image = Image.asset(
      photo.asset,
      key: ValueKey(photo.asset),
      fit: BoxFit.cover,
      alignment: photo.alignment,
      cacheWidth: widget.cacheWidth,
      gaplessPlayback: true,
    );

    return Semantics(
      label: photo.label,
      image: true,
      child: AnimatedSwitcher(
        duration: _HeroSlideshow.fade,
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: still
            ? image
            : TweenAnimationBuilder<double>(
                key: ValueKey(photo.asset),
                tween: Tween(begin: 1.0, end: 1.06),
                duration: _HeroSlideshow.hold + _HeroSlideshow.fade,
                curve: Curves.easeOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: image,
              ),
      ),
    );
  }
}
