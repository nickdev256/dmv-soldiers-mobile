import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'main_shell.dart';

// Onboarding
import '../features/onboarding/OnboardingScreen.dart';
import '../features/onboarding/SplashScreen.dart';
import '../features/onboarding/onboarding_status.dart';

// Authentication
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/otp_verification_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';

// Home
import '../features/home/screens/home_screen.dart';
import '../features/news/screens/news_screen.dart';

// Profile
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/account_settings_screen.dart';

// Feature screens
import '../features/games/screens/games_screen.dart';
import '../features/roster/screens/roster_screen.dart';
import '../features/sponsors/screens/sponsors_screen.dart';
import '../features/coach/screens/ask_coach_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';

// Legal
import '../features/legal/screens/privacy_screen.dart';
import '../features/legal/screens/terms_screen.dart';

abstract final class Routes {
  // Onboarding
  static const String splash = '/';
  static const String onboarding = '/onboarding';

  // Authentication
  static const String signIn = '/sign-in';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify-otp';
  static const String resetPassword = '/reset-password';

  // Main application
  static const String home = '/home';
  static const String news = '/news';
  static const String notifications = '/notifications';

  // Team
  static const String roster = '/roster';

  // Games
  static const String games = '/games';

  // Sponsors
  static const String sponsors = '/sponsors';

  // Ask the Coach
  static const String askCoach = '/ask-coach';

  // Profile
  static const String profile = '/profile';
  static const String accountSettings = '/account-settings';

  // Legal
  static const String privacy = '/privacy';
  static const String terms = '/terms';
}

final GoRouter appRouter = GoRouter(
  initialLocation: Routes.splash,

  // The onboarding shows only once per device: any later attempt to open
  // it (a link, a stray button) goes to Sign in instead.
  redirect: (context, state) =>
      state.matchedLocation == Routes.onboarding && OnboardingStatus.seen
          ? Routes.signIn
          : null,

  routes: [
    // ONBOARDING

    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const SplashScreen(),
    ),

    GoRoute(
      path: Routes.onboarding,
      builder: (context, state) => const PhotoOnboardingScreen(),
    ),

    // AUTHENTICATION
    GoRoute(
      path: Routes.signIn,
      builder: (context, state) => const LoginScreen(),
    ),

    GoRoute(
      path: Routes.register,
      builder: (context, state) => const RegisterScreen(),
    ),

    GoRoute(
      path: Routes.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),

    GoRoute(
      path: Routes.verifyOtp,
      builder: (context, state) {
        final email = state.uri.queryParameters['email'] ?? '';
        final purpose =
            state.uri.queryParameters['purpose'] ?? 'password-reset';

        return OtpVerificationScreen(email: email, purpose: purpose);
      },
    ),

    GoRoute(
      path: Routes.resetPassword,
      builder: (context, state) {
        final email = state.uri.queryParameters['email'] ?? '';

        return ResetPasswordScreen(email: email);
      },
    ),

    // MAIN APPLICATION

    // The five main tabs share one tab bar that stays on screen.
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.games,
              builder: (context, state) => const GamesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.news,
              builder: (context, state) => const NewsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.roster,
              builder: (context, state) => const RosterScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.profile,
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: Routes.notifications,
      builder: (context, state) => const NotificationsScreen(),
    ),

    // SPONSORS
    GoRoute(
      path: Routes.sponsors,
      builder: (context, state) => const SponsorsScreen(),
    ),

    // ASK THE COACH
    GoRoute(
      path: Routes.askCoach,
      builder: (context, state) => const AskCoachScreen(),
    ),

    // PROFILE
    GoRoute(
      path: Routes.accountSettings,
      builder: (context, state) => const AccountSettingsScreen(),
    ),

    // LEGAL
    GoRoute(
      path: Routes.privacy,
      builder: (context, state) => const PrivacyScreen(),
    ),

    GoRoute(
      path: Routes.terms,
      builder: (context, state) => const TermsScreen(),
    ),
  ],
);

/// Opens [route] the right way: the five main tabs switch tabs (keeping the
/// tab bar), every other page opens on top with a back button.
void openRoute(BuildContext context, String route) {
  const tabs = {
    Routes.home,
    Routes.games,
    Routes.news,
    Routes.roster,
    Routes.profile,
  };
  if (tabs.contains(route)) {
    context.go(route);
  } else {
    context.push(route);
  }
}
