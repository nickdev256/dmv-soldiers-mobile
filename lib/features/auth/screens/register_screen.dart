import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../password_strength.dart';
import '../services/auth_service.dart';
import '../../../shared/utils/us_phone.dart';
import '../../../shared/widgets/photo_header.dart';
import '../../../shared/widgets/rubber_band_loader.dart';

// Screen palette, mapped onto the app's design system.
class _Court {
  static const Color floor = Color(0xFF05080D); // dark court floor
  static const Color floorLight = Color(0xFF16273B);

  static Color get orange => AppColors.primaryContainer;
  static Color get orangeDark => AppColors.primary;
  static const Color line = Colors.white; // headline text and court lines
  static Color get sheet => AppColors.surface;
  static Color get field => AppColors.surfaceContainerLowest;
  static Color get border => AppColors.outlineVariant;
  static Color get ink => AppColors.onSurface;
  static Color get muted => AppColors.onSurfaceVariant;
  static Color get hint => AppColors.outline;
  static Color get success => AppColors.secondary;
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  Country _country = Country.parse('US');
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;
  bool _isLoading = false;

  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () {
      if (!_isLoading) {
        context.push(Routes.terms);
      }
    };

  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () {
      if (!_isLoading) {
        context.push(Routes.privacy);
      }
    };

  PasswordStrength get _passwordStrength =>
      PasswordStrength.of(_passwordController.text);

  // The protected page a guest originally tried to open.
  String? get _requestedDestination =>
      GoRouterState.of(context).uri.queryParameters['from'];

  // Only allow navigation back to known in-app protected routes.
  // This prevents an arbitrary URL from being used as a redirect.
  String _safeDestination(String? destination) {
    const protectedRoutes = <String>{
      Routes.profile,
      Routes.accountSettings,
      Routes.notifications,
      Routes.sponsors,
      Routes.askCoach,
    };

    if (destination == null || destination.isEmpty) {
      return Routes.home;
    }

    final uri = Uri.tryParse(destination);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        !protectedRoutes.contains(uri.path)) {
      return Routes.home;
    }

    return uri.toString();
  }

  void _goToSignIn() {
    final from = _requestedDestination;
    context.go(
      Uri(
        path: Routes.signIn,
        queryParameters: from == null ? null : {'from': from},
      ).toString(),
    );
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();

    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // Input helpers
  // --------------------------------------------------

  /// The phone number as Supabase stores it (+1XXXXXXXXXX for US).
  bool get _isUs => _country.phoneCode == '1';

  String _normalizePhone(String value) =>
      IntlPhone.toE164(_country.phoneCode, value) ??
      '+${_country.phoneCode}${value.replaceAll(RegExp(r'\D'), '')}';

  bool _isValidPhone(String value) =>
      IntlPhone.isValid(_country.phoneCode, value);

  void _pickCountry() {
    FocusScope.of(context).unfocus();
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      favorite: const ['US', 'CA', 'GB'],
      countryListTheme: CountryListThemeData(
        bottomSheetHeight: MediaQuery.sizeOf(context).height * 0.75,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        backgroundColor: AppColors.surface,
        textStyle: TextStyle(color: AppColors.onSurface, fontSize: 15),
        searchTextStyle: TextStyle(color: AppColors.onSurface),
        inputDecoration: InputDecoration(
          hintText: 'Search country or code',
          prefixIcon: const Icon(Icons.search_rounded),
          isDense: true,
        ),
      ),
      onSelect: (country) {
        if (country.countryCode == _country.countryCode) return;
        setState(() {
          _country = country;
          _phoneController.clear();
        });
      },
    );
  }

  /// "🇺🇸 +1 ▾" button inside the phone field.
  Widget _countryButton() {
    return Semantics(
      button: true,
      label:
          'Country code, ${_country.name}, plus ${_country.phoneCode}. '
          'Tap to change.',
      excludeSemantics: true,
      child: InkWell(
        onTap: _isLoading ? null : _pickCountry,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
        child: Container(
          padding: const EdgeInsets.only(left: 12, right: 8),
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            border: Border(right: BorderSide(color: _Court.border)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_country.flagEmoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 6),
              Text(
                '+${_country.phoneCode}',
                style: TextStyle(
                  color: _Court.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(Icons.arrow_drop_down_rounded, color: _Court.hint),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // Registration
  // --------------------------------------------------

  Future<void> _register() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) return;

    if (!_acceptedTerms) {
      _showRegistrationMessage(
        'Please accept the terms and conditions.',
        isError: true,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final firstName = _firstNameController.text.trim();
      final lastName = _lastNameController.text.trim();

      final fullName = '$firstName $lastName';
      final email = _emailController.text.trim().toLowerCase();
      final phone = _normalizePhone(_phoneController.text.trim());

      final response = await _authService.register(
        fullName: fullName,
        email: email,
        password: _passwordController.text,
        phone: phone,
      );

      if (!mounted) return;

      if (response.user == null) {
        _showRegistrationMessage(
          'Supabase did not return a user account. Please try again.',
          isError: true,
        );
        return;
      }

      // Email confirmation is enabled.
      if (response.session == null) {
        final from = _requestedDestination;
        context.go(
          Uri(
            path: Routes.verifyOtp,
            queryParameters: {
              'email': email,
              'purpose': 'register',
              if (from != null && from.isNotEmpty) 'from': from,
            },
          ).toString(),
        );
        return;
      }

      // Email confirmation is disabled: the new account already has a session.
      context.go(_safeDestination(_requestedDestination));
    } on AuthException catch (e) {
      if (!mounted) return;

      debugPrint('SUPABASE AUTH ERROR: ${e.message}');
      debugPrint('SUPABASE AUTH STATUS: ${e.statusCode}');

      _showRegistrationMessage(_registrationError(e.message), isError: true);
    } catch (e, stackTrace) {
      if (!mounted) return;

      debugPrint('REGISTRATION ERROR: $e');
      debugPrint('REGISTRATION STACK TRACE: $stackTrace');

      _showRegistrationMessage(_registrationError(e.toString()), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // Registration messages
  // --------------------------------------------------

  void _showRegistrationMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 7),
        backgroundColor: isError ? AppColors.error : null,
      ),
    );
  }

  // Show meaningful errors without hiding the original
  // Supabase response.
  String _registrationError(String message) {
    final error = message.toLowerCase();

    if (error.contains('already registered') ||
        error.contains('user already exists') ||
        error.contains('already been registered')) {
      return 'An account with this email already exists. Please sign in.';
    }

    if (error.contains('smtp') ||
        error.contains('email delivery') ||
        error.contains('sending email') ||
        error.contains('error sending confirmation') ||
        error.contains('error sending recovery')) {
      return 'Email delivery failed. Check your Supabase SMTP configuration. Details: $message';
    }

    if (error.contains('rate limit') || error.contains('too many requests')) {
      return 'Too many attempts. Please wait before trying again. Details: $message';
    }

    if (error.contains('password')) {
      return 'Password error: $message';
    }

    if (error.contains('invalid email') || error.contains('email address')) {
      return 'Email error: $message';
    }

    if (error.contains('phone')) {
      return 'Phone number error: $message';
    }

    if (error.contains('network') ||
        error.contains('socket') ||
        error.contains('connection')) {
      return 'Network error. Check your internet connection. Details: $message';
    }

    return 'Registration failed: $message';
  }

  // --------------------------------------------------
  // Field styling
  // --------------------------------------------------

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
    Widget? prefix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: _Court.hint, fontSize: 13.5),
      prefixIcon: prefix ?? Icon(icon, color: _Court.hint, size: 20),
      prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      filled: true,
      fillColor: _Court.field,
      isDense: true,
      errorMaxLines: 3,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      enabledBorder: border(_Court.border),
      focusedBorder: border(_Court.orange, 2),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error, 2),
    );
  }

  Widget _visibilityToggle(bool obscured, VoidCallback onTap) {
    return IconButton(
      tooltip: obscured ? 'Show password' : 'Hide password',
      onPressed: _isLoading ? null : onTap,
      padding: EdgeInsets.zero,
      icon: Icon(
        obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: _Court.hint,
        size: 20,
      ),
    );
  }

  // --------------------------------------------------
  // Layout
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    // Header is always dark (court or photo), so the phone's clock and
    // battery icons stay white in both themes.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _Court.floor,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;

            if (wide) {
              return Row(
                children: [
                  Expanded(flex: 5, child: _buildHeroPanel(theme)),
                  Expanded(
                    flex: 6,
                    child: _buildSheet(
                      theme,
                      wide: true,
                      keyboardOpen: keyboardOpen,
                    ),
                  ),
                ],
              );
            }

            // Texture behind everything too, so the sheet's rounded top
            // corners show leather, not a dark gap.
            return DecoratedBox(
              // Matches the dark lower half of the ball photo, so the
              // sheet's rounded top corners blend in.
              decoration: const BoxDecoration(color: Colors.black),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!keyboardOpen) _buildCompactHero(theme),
                  Expanded(
                    child: _buildSheet(
                      theme,
                      wide: false,
                      keyboardOpen: keyboardOpen,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// The team logo.
  Widget _badge(double size) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      filterQuality: FilterQuality.medium,
      semanticLabel: 'DMV Soldiers logo',
    );
  }

  BoxDecoration get _heroDecoration => const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [_Court.floorLight, _Court.floor],
    ),
  );

  // Compact portrait hero.
  Widget _buildCompactHero(ThemeData theme) {
    return Container(
      decoration: _heroDecoration,
      child: Stack(
        children: [
          // Basketball leather, slightly darkened so white text reads.
          Positioned.fill(
            child: Image.asset(
              TeamPhotos.ballSpotlight,
              fit: BoxFit.cover,
              // Show the top of the ball, where the light hits it.
              alignment: const Alignment(0, -0.05),
              excludeFromSemantics: true,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.black.withValues(alpha: 0.15),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ClipRect(child: CustomPaint(painter: _CourtPainter())),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 20, 22),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back to sign in',
                    onPressed: () {
                      _goToSignIn();
                    },
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: _Court.line,
                    ),
                  ),
                  _badge(54),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Join the team',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: _Court.line,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        Text(
                          'Join the DMV Soldiers fan community.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _Court.line.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Wide hero panel.
  Widget _buildHeroPanel(ThemeData theme) {
    return Container(
      decoration: _heroDecoration,
      child: Stack(
        children: [
          // Basketball leather, slightly darkened so white text reads.
          Positioned.fill(
            child: Image.asset(
              TeamPhotos.ballSpotlight,
              fit: BoxFit.cover,
              // Show the top of the ball, where the light hits it.
              alignment: const Alignment(0, -0.05),
              excludeFromSemantics: true,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.black.withValues(alpha: 0.15),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ClipRect(child: CustomPaint(painter: _CourtPainter())),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      tooltip: 'Back to sign in',
                      onPressed: () {
                        _goToSignIn();
                      },
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: _Court.line,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _badge(150),
                              const SizedBox(height: 28),
                              Text(
                                'Join the team',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.displaySmall?.copyWith(
                                  color: _Court.line,
                                  fontWeight: FontWeight.w900,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Join the DMV Soldiers fan community.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: _Court.line.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // Form sheet
  // --------------------------------------------------

  Widget _buildSheet(
    ThemeData theme, {
    required bool wide,
    required bool keyboardOpen,
  }) {
    final radius = wide
        ? const BorderRadius.horizontal(left: Radius.circular(32))
        : const BorderRadius.vertical(top: Radius.circular(32));

    // Material (not a coloured box) so the checkbox's tap ripple shows.
    return Material(
      color: _Court.sheet,
      borderRadius: radius,
      child: SafeArea(
        top: wide,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const horizontalPadding = 20.0;
            final verticalPadding = wide ? 24.0 : 18.0;

            final formWidth = math.min(
              480.0,
              constraints.maxWidth - horizontalPadding * 2,
            );

            final form = SizedBox(
              width: formWidth,
              child: _buildForm(theme, sideBySide: formWidth >= 300),
            );

            if (keyboardOpen) {
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  verticalPadding,
                  horizontalPadding,
                  verticalPadding,
                ),
                child: Center(child: form),
              );
            }

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Center(
                child: FittedBox(fit: BoxFit.scaleDown, child: form),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _gap([double height = 14]) {
    return SizedBox(height: height);
  }

  // Two fields side by side or stacked on narrow screens.
  Widget _pair(Widget first, Widget second, {required bool sideBySide}) {
    if (!sideBySide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, _gap(), second],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    );
  }

  // --------------------------------------------------
  // Registration form
  // --------------------------------------------------

  Widget _buildForm(ThemeData theme, {required bool sideBySide}) {
    final firstNameField = LabeledField(
      label: 'First name',
      child: TextFormField(
        controller: _firstNameController,
        enabled: !_isLoading,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.givenName],
        decoration: _fieldDecoration(
          hint: 'Enter first name',
          icon: Icons.person_outline,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'First name is required';
          }

          return null;
        },
      ),
    );

    final lastNameField = LabeledField(
      label: 'Last name',
      child: TextFormField(
        controller: _lastNameController,
        enabled: !_isLoading,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.familyName],
        decoration: _fieldDecoration(
          hint: 'Enter last name',
          icon: Icons.person_outline,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Last name is required';
          }

          return null;
        },
      ),
    );

    final phoneField = LabeledField(
      label: 'Phone number',
      child: TextFormField(
        controller: _phoneController,
        enabled: !_isLoading,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.telephoneNumberNational],
        inputFormatters: [
          _isUs
              ? const UsPhoneInputFormatter()
              : const DigitsPhoneInputFormatter(),
        ],
        decoration: _fieldDecoration(
          hint: _isUs ? UsPhone.example : 'Phone number',
          icon: Icons.phone_outlined,
          prefix: _countryButton(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Phone number is required';
          }

          if (!_isValidPhone(value)) {
            return _country.countryCode == 'US'
                ? 'Enter a valid US number, e.g. ${UsPhone.example}'
                : 'Enter a valid ${_country.name} phone number';
          }

          return null;
        },
      ),
    );

    final emailField = LabeledField(
      label: 'Email address',
      child: TextFormField(
        controller: _emailController,
        enabled: !_isLoading,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.email],
        decoration: _fieldDecoration(
          hint: 'Enter email address',
          icon: Icons.email_outlined,
        ),
        validator: (value) {
          final email = value?.trim() ?? '';

          if (email.isEmpty) {
            return 'Email is required';
          }

          if (!isValidEmail(email)) {
            return 'Enter a valid email address';
          }

          return null;
        },
      ),
    );

    final passwordField = LabeledField(
      label: 'Password',
      child: TextFormField(
        controller: _passwordController,
        enabled: !_isLoading,
        obscureText: _obscurePassword,
        onChanged: (_) {
          setState(() {});
        },
        textInputAction: TextInputAction.next,
        decoration: _fieldDecoration(
          hint: 'Create password',
          icon: Icons.lock_outline,
          suffix: _visibilityToggle(_obscurePassword, () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          }),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Password is required';
          }

          if (!_passwordStrength.meetsAll) {
            return 'Password does not meet all requirements';
          }

          return null;
        },
      ),
    );

    final confirmField = LabeledField(
      label: 'Confirm password',
      child: TextFormField(
        controller: _confirmPasswordController,
        enabled: !_isLoading,
        obscureText: _obscureConfirmPassword,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _register(),
        decoration: _fieldDecoration(
          hint: 'Repeat password',
          icon: Icons.lock_outline,
          suffix: _visibilityToggle(_obscureConfirmPassword, () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          }),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please confirm your password';
          }

          if (value != _passwordController.text) {
            return 'Passwords do not match';
          }

          return null;
        },
      ),
    );

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Create your account',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: _Court.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'It takes a minute. Then you are in the huddle.',
            style: theme.textTheme.bodySmall?.copyWith(color: _Court.muted),
          ),
          _gap(16),

          _pair(firstNameField, lastNameField, sideBySide: sideBySide),
          _gap(),

          // Full width: the country code needs the room.
          phoneField,
          _gap(),
          emailField,
          _gap(),

          _pair(passwordField, confirmField, sideBySide: sideBySide),
          _gap(12),

          // Password requirements.
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            decoration: BoxDecoration(
              color: _Court.orange.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _Court.orange.withValues(alpha: 0.18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Password requirements',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: _Court.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    _PasswordRule(
                      text: 'At least 8 characters',
                      passed: _passwordStrength.hasLength,
                    ),
                    _PasswordRule(
                      text: 'At least one uppercase letter',
                      passed: _passwordStrength.hasUppercase,
                    ),
                    _PasswordRule(
                      text: 'At least one symbol',
                      passed: _passwordStrength.hasSymbol,
                    ),
                  ],
                ),
              ],
            ),
          ),

          _gap(4),

          // Terms and privacy acceptance.
          CheckboxListTile(
            value: _acceptedTerms,
            onChanged: _isLoading
                ? null
                : (value) {
                    setState(() {
                      _acceptedTerms = value ?? false;
                    });
                  },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            dense: true,
            visualDensity: VisualDensity.compact,
            activeColor: _Court.orange,
            checkColor: AppColors.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            title: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 12.5, color: _Court.ink),
                children: [
                  const TextSpan(text: 'I am 13 or older and agree to the '),
                  TextSpan(
                    text: 'Terms of Service',
                    recognizer: _termsTap,
                    style: TextStyle(
                      color: _Court.orangeDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy',
                    recognizer: _privacyTap,
                    style: TextStyle(
                      color: _Court.orangeDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),

          _gap(4),

          // Create account button.
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _isLoading ? null : _register,
              style: FilledButton.styleFrom(
                backgroundColor: _Court.orange,
                foregroundColor: AppColors.onPrimary,
                disabledBackgroundColor: _Court.orange.withValues(alpha: 0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                      height: 22,
                      width: 33,
                      child: RubberBandLoader(
                        strokeWidth: 2,
                        color: AppColors.onPrimary,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sports_basketball, size: 22),
                        SizedBox(width: 10),
                        Text(
                          'Create account',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          _gap(4),

          // Existing account link.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  'Already on the team?',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: _Court.muted,
                  ),
                ),
              ),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        _goToSignIn();
                      },
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(
                  'Sign in',
                  style: TextStyle(
                    color: _Court.orangeDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// Password requirement indicator
// --------------------------------------------------

class _PasswordRule extends StatelessWidget {
  const _PasswordRule({required this.text, required this.passed});

  final String text;
  final bool passed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          passed ? Icons.check_circle : Icons.circle_outlined,
          size: 16,
          color: passed ? _Court.success : _Court.muted,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: passed ? _Court.ink : _Court.muted,
            fontWeight: passed ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------
// Basketball court background painter
// --------------------------------------------------

class _CourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _Court.line.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final w = size.width;
    final h = size.height;
    final cx = w * 0.78;

    final keyWidth = math.min(math.min(w * 0.34, 170.0), h * 0.9);

    final keyHeight = h * 0.85;

    canvas.drawRect(
      Rect.fromLTWH(cx - keyWidth / 2, 0, keyWidth, keyHeight),
      paint,
    );

    canvas.drawCircle(Offset(cx, keyHeight), keyWidth / 2, paint);

    final basket = Offset(cx, h * 0.08);

    final radius = math.min(math.min(w * 0.42, 240.0), h * 1.6);

    const edge = 0.18;

    canvas.drawArc(
      Rect.fromCircle(center: basket, radius: radius),
      edge,
      math.pi - 2 * edge,
      false,
      paint,
    );

    final dx = radius * math.cos(edge);
    final dy = basket.dy + radius * math.sin(edge);

    canvas.drawLine(Offset(cx - dx, dy), Offset(cx - dx, 0), paint);

    canvas.drawLine(Offset(cx + dx, dy), Offset(cx + dx, 0), paint);

    canvas.drawCircle(basket, 9, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
