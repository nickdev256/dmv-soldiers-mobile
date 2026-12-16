import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../shared/widgets/arrow_label.dart';

/// One full-screen page of the opening onboarding: a photo or a video.
class _PhotoPage {
  const _PhotoPage({
    this.image,
    this.video,
    required this.headline,
    required this.highlight,
    required this.body,
  });

  final String? image;
  final String? video;
  final String headline;
  final String highlight;
  final String body;
}

const _pages = [
  _PhotoPage(
    image: 'assets/images/onboarding_1.jpg',
    headline: 'LACE UP.',
    highlight: 'GAME DAY STARTS HERE.',
    body: 'Everything DMV Soldiers, in your pocket.',
  ),
  _PhotoPage(
    image: 'assets/images/onboarding_2.jpg',
    headline: 'ONE TEAM.',
    highlight: 'ONE MISSION.',
    body: 'Get to know the players, the coach and every move they make.',
  ),
  _PhotoPage(
    video: 'assets/videos/onboarding_3.mp4',
    headline: 'FEEL THE',
    highlight: 'ENERGY.',
    body: 'Join the Soldier Nation and never miss a moment.',
  ),
  _PhotoPage(
    video: 'assets/videos/onboarding_4.mp4',
    headline: 'WE ARE',
    highlight: 'DMV SOLDIERS.',
    body: 'Your team. Your city. Let\'s get started.',
  ),
];

/// Opening onboarding: two photos and two videos, shown right after the logo.
class PhotoOnboardingScreen extends StatefulWidget {
  const PhotoOnboardingScreen({super.key});

  @override
  State<PhotoOnboardingScreen> createState() =>
      _PhotoOnboardingScreenState();
}

class _PhotoOnboardingScreenState extends State<PhotoOnboardingScreen> {
  final _controller = PageController();

  int _index = 0;
  bool _finishing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Saves that onboarding has been completed or skipped.
  Future<void> _finishOnboarding() async {
    if (_finishing) return;

    _finishing = true;

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setBool('has_completed_onboarding', true);
    } catch (error) {
      debugPrint('Could not save onboarding status: $error');
    }

    if (!mounted) return;

    context.go(Routes.signIn);
  }

  void _next() {
    if (_finishing) return;

    if (_index < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // Header is always dark (court or photo), so the phone's clock and
    // battery icons stay white in both themes.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) {
                setState(() => _index = i);
              },
              itemBuilder: (context, i) {
                final page = _pages[i];

                return page.video != null
                    ? _VideoBackground(page.video!)
                    : _PhotoBackground(page.image!);
              },
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _finishOnboarding,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withValues(
                            alpha: 0.15,
                          ),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                        ),
                        child: const Text('SKIP'),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: SingleChildScrollView(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: _Caption(
                              key: ValueKey(_index),
                              page: _pages[_index],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        for (var i = 0; i < _pages.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(right: 6),
                            width: i == _index ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: i == _index
                                  ? AppPalette.light.primaryContainer
                                  : Colors.white.withValues(alpha: 0.4),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _next,
                        style: FilledButton.styleFrom(
                          textStyle: text.headlineSmall,
                        ),
                        child: ArrowLabel(
                          _index == _pages.length - 1
                              ? 'GET STARTED'
                              : 'NEXT',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The photo filling the screen, darkened at the bottom so text reads well.
class _PhotoBackground extends StatelessWidget {
  const _PhotoBackground(this.image);

  final String image;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(image, fit: BoxFit.cover),
        const _BottomShade(),
      ],
    );
  }
}

/// A muted video filling the screen, looping, with the same dark shading.
class _VideoBackground extends StatefulWidget {
  const _VideoBackground(this.video);

  final String video;

  @override
  State<_VideoBackground> createState() => _VideoBackgroundState();
}

class _VideoBackgroundState extends State<_VideoBackground> {
  late final VideoPlayerController _player =
  VideoPlayerController.asset(widget.video);

  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await _player.initialize();
      await _player.setVolume(0);
      await _player.setLooping(true);
      await _player.play();

      if (mounted) {
        setState(() => _ready = true);
      }
    } catch (error) {
      debugPrint('Onboarding video could not start: $error');
      // If the video can't play, the dark backdrop stays.
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: AppPalette.light.onSurface),
        if (_ready)
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: _player.value.size.width,
              height: _player.value.size.height,
              child: VideoPlayer(_player),
            ),
          ),
        const _BottomShade(),
      ],
    );
  }
}

/// Dark gradient over the bottom of a photo or video so text reads well.
class _BottomShade extends StatelessWidget {
  const _BottomShade();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.45, 1],
              colors: [
                Colors.black.withValues(alpha: 0.25),
                Colors.black.withValues(alpha: 0.05),
                Colors.black.withValues(alpha: 0.85),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({
    super.key,
    required this.page,
  });

  final _PhotoPage page;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          page.headline,
          style: text.displayLarge?.copyWith(
            color: Colors.white,
          ),
        ),
        Text(
          page.highlight,
          style: text.displayLarge?.copyWith(
            color: AppPalette.light.primaryContainer,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          page.body,
          style: text.bodyLarge?.copyWith(
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}