import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';

/// Screen 01 – Brand splash: just the DMV Soldiers logo.
///
/// The logo fades and grows in, then the app moves on to the photo onboarding by
/// itself. Tapping anywhere skips the wait.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// How long the logo stays on screen before the onboarding opens.
  static const duration = Duration(milliseconds: 2500);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );

  late final Animation<double> _scale = Tween(
    begin: 0.85,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

  late final Timer _timer = Timer(SplashScreen.duration, _goNext);

  bool _left = false;

  @override
  void initState() {
    super.initState();
    _timer; // start the countdown
  }

  void _goNext() {
    if (_left || !mounted) return;
    _left = true;
    context.go(Routes.onboarding);
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoWidth = (size.shortestSide * 0.62).clamp(180.0, 360.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goNext,
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Image.asset(
                'assets/images/logo_placeholder.png',
                width: logoWidth,
                semanticLabel: 'DMV Soldiers logo',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
