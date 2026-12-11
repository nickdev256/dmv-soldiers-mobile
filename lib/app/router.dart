import 'package:go_router/go_router.dart';

import '../features/onboarding/intro_screen.dart';
import '../features/onboarding/photo_onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../shared/widgets/coming_soon_screen.dart';

/// All screen paths in one place, so screens never hard-code strings.
abstract final class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const intro = '/intro';
  static const signIn = '/sign-in';
  static const notifications = '/notifications';
  static const home = '/home';
  static const roster = '/roster';
  static const privacy = '/privacy';
  static const terms = '/terms';
}

GoRoute _placeholder(String path, String title) => GoRoute(
  path: path,
  builder: (context, state) => ComingSoonScreen(title: title),
);

final appRouter = GoRouter(
  initialLocation: Routes.splash,
  routes: [
    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: Routes.onboarding,
      builder: (context, state) => const PhotoOnboardingScreen(),
    ),
    GoRoute(
      path: Routes.intro,
      builder: (context, state) => const IntroScreen(),
    ),
    // Placeholders until each screen is built.
    _placeholder(Routes.signIn, 'Sign In'),
    _placeholder(Routes.notifications, 'Notifications'),
    _placeholder(Routes.home, 'Home'),
    _placeholder(Routes.roster, 'Roster'),
    _placeholder(Routes.privacy, 'Privacy Policy'),
    _placeholder(Routes.terms, 'Terms of Service'),
  ],
);
