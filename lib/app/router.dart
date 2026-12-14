
import 'package:go_router/go_router.dart';

// Onboarding
import '../features/onboarding/intro_screen.dart';
import '../features/onboarding/photo_onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';

// Authentication
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/otp_verification_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';

// Home
import '../features/home/screens/home_screen.dart';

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
  static const String intro = '/intro';

  // Authentication
  static const String signIn = '/sign-in';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify-otp';
  static const String resetPassword = '/reset-password';

  // Main application
  static const String home = '/home';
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

    GoRoute(
      path: Routes.intro,
      builder: (context, state) => const IntroScreen(),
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

        return OtpVerificationScreen(
          email: email,
          purpose: purpose,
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

    // MAIN APPLICATION

    GoRoute(
      path: Routes.home,
      builder: (context, state) => const HomeScreen(),
    ),

    GoRoute(
      path: Routes.notifications,
      builder: (context, state) => const NotificationsScreen(),
    ),

    // TEAM

    GoRoute(
      path: Routes.roster,
      builder: (context, state) => const RosterScreen(),
    ),

    // GAMES

    GoRoute(
      path: Routes.games,
      builder: (context, state) => const GamesScreen(),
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
      path: Routes.profile,
      builder: (context, state) => const ProfileScreen(),
    ),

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
