import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import 'steps/fan_experience_step.dart';
import 'steps/team_intro_step.dart';
import 'widgets/onboarding_widgets.dart';

/// Screens 02 + 03 – the two-step new-fan intro, swipeable.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pages = PageController();
  int _index = 0;

  static const _titles = ['Onboarding Mission', 'Onboarding Game Day'];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 350),
    curve: Curves.easeOutCubic,
  );

  void _finish() => context.go(Routes.signIn);

  void _back() {
    if (_index > 0) {
      _goTo(_index - 1);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.splash);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_index - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              OnboardingTopBar(title: _titles[_index], onBack: _back),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Row(
                  children: [
                    StepIndicator(count: 2, index: _index),
                    const Spacer(),
                    TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.surfaceContainer,
                        foregroundColor: AppColors.onSurface,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: const Text('SKIP TO APP'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: [
                    TeamIntroStep(onNext: () => _goTo(1)),
                    FanExperienceStep(
                      onGetStarted: _finish,
                      onBack: () => _goTo(0),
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
