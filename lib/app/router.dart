
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  // Public main application
  static const String home = '/home';
  static const String games = '/games';
  static const String news = '/news';
  static const String roster = '/roster';

  // Protected features
  static const String profile = '/profile';
  static const String accountSettings = '/account-settings';
  static const String notifications = '/notifications';
  static const String sponsors = '/sponsors';
  static const String askCoach = '/ask-coach';

  // Legal
  static const String privacy = '/privacy';
  static const String terms = '/terms';
}

// --------------------------------------------------
// PUBLIC ROUTES
// --------------------------------------------------

/// Pages available to visitors without an account.
const Set<String> _publicRoutes = {
  Routes.home,
  Routes.games,
  Routes.news,
  Routes.roster,
};

/// Authentication and legal pages accessible without an account.
const Set<String> _publicUtilityRoutes = {
  Routes.splash,
  Routes.onboarding,
  Routes.signIn,
  Routes.register,
  Routes.forgotPassword,
  Routes.verifyOtp,
  Routes.resetPassword,
  Routes.privacy,
  Routes.terms,
};

// --------------------------------------------------
// PROTECTED ROUTES
// --------------------------------------------------

/// Pages that require a signed-in Supabase user.
const Set<String> _protectedRoutes = {
  Routes.profile,
  Routes.accountSettings,
  Routes.notifications,
  Routes.sponsors,
  Routes.askCoach,
};

/// Returns a safe protected destination.
///
/// Only known protected routes are accepted. External URLs,
/// public pages and unknown paths are rejected.
///
/// If no valid destination is supplied, the user goes to Home.
String safeProtectedDestination(String? destination) {
  if (destination == null || destination.isEmpty) {
    return Routes.home;
  }

  final uri = Uri.tryParse(destination);

  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      !_protectedRoutes.contains(uri.path)) {
    return Routes.home;
  }

  return uri.toString();
}

// --------------------------------------------------
// AUTHENTICATION REFRESH
// --------------------------------------------------

/// Keeps GoRouter informed when Supabase authentication changes.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier() {
    _subscription =
        Supabase.instance.client.auth.onAuthStateChange.listen(
              (_) => notifyListeners(),
        );
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final _authRefreshNotifier = _AuthRefreshNotifier();

// --------------------------------------------------
// ROUTER
// --------------------------------------------------

final GoRouter appRouter = GoRouter(
  initialLocation: Routes.splash,
  refreshListenable: _authRefreshNotifier,

  // ------------------------------------------------
  // ROUTE GUARD
  // ------------------------------------------------

  redirect: (context, state) {
    final location = state.matchedLocation;

    final isAuthenticated =
        Supabase.instance.client.auth.currentSession != null;

    // A visitor should only see onboarding once per device.
    if (location == Routes.onboarding && OnboardingStatus.seen) {
      return Routes.home;
    }

    // If an authenticated user opens Sign In or Register,
    // send them to their requested protected page or Home.
    if (isAuthenticated &&
        (location == Routes.signIn ||
            location == Routes.register)) {
      final requestedDestination = safeProtectedDestination(
        state.uri.queryParameters['from'],
      );

      return requestedDestination;
    }

    // Public application pages are available to everyone.
    if (_publicRoutes.contains(location)) {
      return null;
    }

    // Authentication, onboarding and legal pages remain public.
    if (_publicUtilityRoutes.contains(location)) {
      return null;
    }

    // Protect account-only features.
    if (_protectedRoutes.contains(location) && !isAuthenticated) {
      return Uri(
        path: Routes.signIn,
        queryParameters: {
          'from': state.uri.toString(),
        },
      ).toString();
    }

    return null;
  },

  // ------------------------------------------------
  // APPLICATION ROUTES
  // ------------------------------------------------

  routes: [
    // ----------------------------------------------
    // ONBOARDING AND SPLASH
    // ----------------------------------------------

    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const SplashScreen(),
    ),

    GoRoute(
      path: Routes.onboarding,
      builder: (context, state) => const PhotoOnboardingScreen(),
    ),

    // ----------------------------------------------
    // AUTHENTICATION
    // ----------------------------------------------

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

        final from = state.uri.queryParameters['from'];

        return OtpVerificationScreen(
          email: email,
          purpose: purpose,
          from: from,
        );
      },
    ),

    GoRoute(
      path: Routes.resetPassword,
      builder: (context, state) {
        final email = state.uri.queryParameters['email'] ?? '';

        return ResetPasswordScreen(email: email);
      },
    ),

    // ----------------------------------------------
    // MAIN APPLICATION
    // ----------------------------------------------

    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShell(
          navigationShell: navigationShell,
        );
      },
      branches: [
        // HOME - PUBLIC
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),

        // GAMES - PUBLIC
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.games,
              builder: (context, state) => const GamesScreen(),
            ),
          ],
        ),

        // NEWS - PUBLIC
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.news,
              builder: (context, state) => const NewsScreen(),
            ),
          ],
        ),

        // ROSTER - PUBLIC
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.roster,
              builder: (context, state) => const RosterScreen(),
            ),
          ],
        ),

        // PROFILE - PROTECTED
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

    // ----------------------------------------------
    // PROTECTED FEATURES
    // ----------------------------------------------

    GoRoute(
      path: Routes.notifications,
      builder: (context, state) => const NotificationsScreen(),
    ),

    GoRoute(
      path: Routes.sponsors,
      builder: (context, state) => const SponsorsScreen(),
    ),

    GoRoute(
      path: Routes.askCoach,
      builder: (context, state) => const AskCoachScreen(),
    ),

    GoRoute(
      path: Routes.accountSettings,
      builder: (context, state) => const AccountSettingsScreen(),
    ),

    // ----------------------------------------------
    // LEGAL
    // ----------------------------------------------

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

// --------------------------------------------------
// NAVIGATION HELPER
// --------------------------------------------------

/// Opens a main tab or pushes a secondary page.
///
/// Authentication is still enforced by the router.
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
