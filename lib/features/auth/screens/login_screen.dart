import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/confetti_burst.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/google_logo.dart';
import '../services/auth_service.dart';
import '../services/face_id_service.dart';
import '../widgets/face_id_overlay.dart';
import '../../../shared/utils/us_phone.dart';
import '../../../shared/widgets/photo_header.dart';
import '../../../shared/widgets/rubber_band_loader.dart';

// Screen palette mapped onto the existing app design system.
class _Court {
  static const Color floor = Color(0xFF05080D);
  static const Color floorLight = Color(0xFF16273B);

  static Color get orange => AppColors.primaryContainer;
  static Color get orangeDark => AppColors.primary;
  static const Color line = Colors.white;
  static Color get sheet => AppColors.surface;
  static Color get field => AppColors.surfaceContainerLowest;
  static Color get border => AppColors.outlineVariant;
  static Color get ink => AppColors.onSurface;
  static Color get muted => AppColors.onSurfaceVariant;
  static Color get hint => AppColors.outline;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  final AuthService _authService = AuthService();
  final FaceIdService _faceId = FaceIdService();
  final _faceIdOverlay = FaceIdOverlayController();

  /// Set when the fan cancels the Face ID card while the phone is asking.
  bool _faceIdCancelled = false;

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _dropStarted = false;

  /// Friendly explanation shown under the fields after a failed sign in.
  String? _errorHint;

  /// True for the short celebration after a successful sign in.
  bool _signedIn = false;

  final _signInButtonKey = GlobalKey();

  // The arrow on the Sign in button flies off to the right when tapped.
  late final AnimationController _arrowController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  // A short side-to-side shake of the fields when sign in fails.
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );

  // Basketball entrance animation.
  late final AnimationController _dropController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3500),
  );

  late final Animation<double> _drop = CurvedAnimation(
    parent: _dropController,
    curve: Curves.bounceOut,
  );

  // The protected page the guest originally tried to open.
  String? get _requestedDestination {
    return GoRouterState.of(context).uri.queryParameters['from'];
  }

  // --------------------------------------------------
  // Navigation
  // --------------------------------------------------

  void _goToRegister() {
    final from = _requestedDestination;

    context.go(
      Uri(
        path: Routes.register,
        queryParameters: from == null || from.isEmpty ? null : {'from': from},
      ).toString(),
    );
  }

  void _goToForgotPassword() {
    final from = _requestedDestination;

    context.go(
      Uri(
        path: Routes.forgotPassword,
        queryParameters: from == null || from.isEmpty ? null : {'from': from},
      ).toString(),
    );
  }

  void _goToDestination() {
    context.go(safeProtectedDestination(_requestedDestination));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_dropStarted) return;

    _dropStarted = true;

    if (MediaQuery.of(context).disableAnimations) {
      _dropController.value = 1;
    } else {
      _dropController.forward();
    }
  }

  @override
  void dispose() {
    _faceIdOverlay.close();
    _dropController.dispose();
    _shakeController.dispose();
    _arrowController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // Authentication and phone numbers (US format)
  // --------------------------------------------------

  bool get _isEmail {
    return _identifierController.text.trim().contains('@');
  }

  /// The phone number as Supabase stores it: US numbers become
  /// +1XXXXXXXXXX; numbers with another country code stay as typed.
  String _normalizePhoneNumber(String value) =>
      UsPhone.toE164(value) ?? value.replaceAll(RegExp(r'[\s\-().]'), '');

  String? _validateIdentifier(String? value) {
    final identifier = value?.trim() ?? '';

    if (identifier.isEmpty) {
      return 'Enter your email address or phone number';
    }

    if (identifier.contains('@')) {
      final validEmail = RegExp(
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      ).hasMatch(identifier);

      if (!validEmail) {
        return 'Enter a valid email address';
      }

      return null;
    }

    if (!UsPhone.isValid(identifier)) {
      return 'Enter a valid email or US phone number, e.g. ${UsPhone.example}';
    }

    return null;
  }

  /// Shakes the fields, then slides the friendly hint out under them.
  Future<void> _showSignInError(String? hint) async {
    _arrowController.reset();
    HapticFeedback.mediumImpact();
    setState(() => _errorHint = null);
    await _shakeController.forward(from: 0);
    if (!mounted || hint == null) return;
    setState(() => _errorHint = hint);
  }

  /// Puts Supabase's error into plain, friendly words.
  String _friendlyError(AuthException e) {
    final message = e.message.toLowerCase();

    if (message.contains('invalid login credentials')) {
      return _isEmail
          ? "That email and password don't match. Check for typos, "
                'or tap Forgot password.'
          : "That phone number and password don't match. Check for typos, "
                'or tap Forgot password.';
    }
    if (message.contains('email not confirmed')) {
      return 'Please confirm your email first. Check your inbox for the code '
          'we sent you.';
    }
    if (message.contains('phone not confirmed')) {
      return 'Please confirm your phone number first. Check your messages '
          'for the code we sent you.';
    }
    if (message.contains('too many') || message.contains('rate limit')) {
      return 'Too many tries. Take a short break, then try again.';
    }
    return e.message;
  }

  /// Where the Sign in button is on screen, for the confetti to start from.
  Offset? _signInButtonCenter() {
    final box =
        _signInButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  /// Hides the hint as soon as the fan starts fixing their details.
  void _clearErrorHint() {
    if (_errorHint != null) setState(() => _errorHint = null);
  }

  /// Face ID sign in: the phone confirms it's the fan, then the login
  /// saved at their last password sign in is used.
  Future<void> _continueWithFaceId() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    _clearErrorHint();

    if (!await _faceId.isAvailable()) {
      if (!mounted) return;
      _showSignInError(
        "Face ID isn't set up on this phone. Turn it on in Settings, "
        'or sign in with your password.',
      );
      return;
    }
    if (!await _faceId.hasSavedLogin()) {
      if (!mounted) return;
      _showSignInError(
        'Sign in with your password once on this phone, and Face ID '
        'will work next time.',
      );
      return;
    }
    if (!mounted) return;

    setState(() => _isLoading = true);
    _faceIdCancelled = false;
    _faceIdOverlay.show(
      context,
      onCancel: () {
        _faceIdCancelled = true;
        _faceIdOverlay.close();
      },
    );

    try {
      // Let the scan play for a moment before the phone asks.
      await Future<void>.delayed(const Duration(milliseconds: 900));
      final login = _faceIdCancelled ? null : await _faceId.unlock();
      if (!mounted) return;
      if (login == null || _faceIdCancelled) {
        _faceIdOverlay.close();
        if (!_faceIdCancelled) {
          _showSignInError(
            "Face ID didn't match. Try again, or sign in with your password.",
          );
        }
        return;
      }

      _faceIdOverlay.stage.value = FaceIdStage.processing;
      final isEmail = login.identifier.contains('@');
      final response = await _authService.signIn(
        email: isEmail ? login.identifier : null,
        phone: isEmail ? null : _normalizePhoneNumber(login.identifier),
        password: login.password,
      );
      if (!mounted) return;
      if (response.session == null) {
        _faceIdOverlay.close();
        _showSignInError('Sign in was not completed. Please try again.');
        return;
      }

      HapticFeedback.lightImpact();
      _faceIdOverlay.stage.value = FaceIdStage.unlocked;
      await Future<void>.delayed(const Duration(milliseconds: 900));
      _faceIdOverlay.close();
      if (!mounted) return;
      _goToDestination();
    } on AuthException catch (e) {
      _faceIdOverlay.close();
      if (!mounted) return;
      // The saved password no longer works (changed elsewhere): forget it.
      if (e.message.toLowerCase().contains('invalid login credentials')) {
        await _faceId.clearSavedLogin();
        if (!mounted) return;
        _showSignInError(
          'Your password has changed since Face ID was set up. Sign in '
          'with your new password to turn Face ID back on.',
        );
        return;
      }
      _showSignInError(_friendlyError(e));
    } catch (_) {
      _faceIdOverlay.close();
      if (!mounted) return;
      _showSignInError(
        "We couldn't reach the server. Check your internet connection "
        'and try again.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Social sign in needs each provider switched on in Supabase first.
  void _continueWithSocial(String provider) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Sign in with $provider is coming soon.')),
      );
  }

  Future<void> _signIn() async {
    if (_isLoading) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      _showSignInError(null);
      return;
    }

    FocusScope.of(context).unfocus();

    final identifier = _identifierController.text.trim();
    final isEmail = _isEmail;

    setState(() {
      _isLoading = true;
      _errorHint = null;
    });

    // Let the arrow fly off before the spinner takes its place.
    await _arrowController.forward(from: 0);
    if (!mounted) return;
    setState(() {}); // swap the button content for the spinner

    try {
      final response = await _authService.signIn(
        email: isEmail ? identifier : null,
        phone: isEmail ? null : _normalizePhoneNumber(identifier),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (response.user == null || response.session == null) {
        _showSignInError('Sign in was not completed. Please try again.');
        return;
      }

      // Keep this login so "Continue with Face ID" works next time.
      await _faceId.saveLogin(
        identifier: identifier,
        password: _passwordController.text,
      );
      if (!mounted) return;

      // A moment of celebration: a tick on the button and confetti
      // bursting out of it, then on to the app.
      HapticFeedback.lightImpact();
      setState(() => _signedIn = true);
      await showConfettiBurst(context, origin: _signInButtonCenter());
      if (!mounted) return;

      // Return the user to the protected page they originally selected.
      // If there is no valid destination, return to Home.
      _goToDestination();
    } on AuthException catch (e) {
      if (!mounted) return;
      _showSignInError(_friendlyError(e));
    } catch (e) {
      if (!mounted) return;
      _showSignInError(
        "We couldn't reach the server. Check your internet connection "
        'and try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // Field decoration
  // --------------------------------------------------

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: _Court.hint),
      prefixIcon: Icon(icon, color: _Court.hint, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: _Court.field,
      isDense: true,
      errorMaxLines: 2,
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      enabledBorder: border(_Court.border),
      focusedBorder: border(_Court.orange, 2),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error, 2),
    );
  }

  // --------------------------------------------------
  // Main layout
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;

    // Header is always dark (court or photo), so the phone's clock and
    // battery icons stay white in both themes.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _Court.floor,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide =
                constraints.maxWidth >= 900 ||
                (constraints.maxWidth > constraints.maxHeight &&
                    constraints.maxWidth >= 600);

            if (wide) {
              final sheetWidth = constraints.maxWidth * 6 / 11;

              return Row(
                children: [
                  Expanded(flex: 5, child: _buildHeroPanel(theme)),
                  Expanded(
                    flex: 6,
                    child: _buildSheetShell(
                      wide: true,
                      child: _fitOrScroll(
                        theme,
                        sheetWidth: sheetWidth,
                        keyboardOpen: keyboardOpen,
                        maxHeight: double.infinity,
                        vPad: 24,
                      ),
                    ),
                  ),
                ],
              );
            }

            if (keyboardOpen) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildSheetShell(
                      wide: false,
                      child: _fitOrScroll(
                        theme,
                        sheetWidth: constraints.maxWidth,
                        keyboardOpen: true,
                        maxHeight: double.infinity,
                        vPad: 20,
                      ),
                    ),
                  ),
                ],
              );
            }

            final maxSheetHeight = constraints.maxHeight * 0.88;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildHero(theme)),
                _buildSheetShell(
                  wide: false,
                  child: _fitOrScroll(
                    theme,
                    sheetWidth: constraints.maxWidth,
                    keyboardOpen: false,
                    maxHeight: maxSheetHeight,
                    vPad: 20,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSheetShell({required bool wide, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: _Court.sheet,
        borderRadius: wide
            ? const BorderRadius.horizontal(left: Radius.circular(32))
            : const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(top: wide, child: child),
    );
  }

  Widget _fitOrScroll(
    ThemeData theme, {
    required double sheetWidth,
    required bool keyboardOpen,
    required double maxHeight,
    required double vPad,
  }) {
    const hPad = 24.0;

    final formWidth = math.min(460.0, sheetWidth - hPad * 2);

    final form = SizedBox(width: formWidth, child: _buildForm(theme));

    if (keyboardOpen) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(hPad, vPad, hPad, vPad),
        child: Center(child: form),
      );
    }

    final bottomInset = MediaQuery.of(context).padding.bottom;

    final cap = maxHeight.isFinite
        ? maxHeight - vPad * 2 - bottomInset
        : double.infinity;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: math.max(cap, 120)),
          child: FittedBox(fit: BoxFit.scaleDown, child: form),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // Hero section
  // --------------------------------------------------

  BoxDecoration get _heroDecoration => const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [_Court.floorLight, _Court.floor],
    ),
  );

  /// The team logo (it drops in when the screen opens).
  Widget _badge(double size) {
    final ball = Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      filterQuality: FilterQuality.medium,
      semanticLabel: 'DMV Soldiers logo',
    );

    return AnimatedBuilder(
      animation: _drop,
      child: ball,
      builder: (context, child) {
        final value = _drop.value;

        return Opacity(
          opacity: math.min(1.0, value * 2.5),
          child: Transform.translate(
            offset: Offset(0, -size * 1.6 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }

  Widget _heroContent(ThemeData theme, {required bool large}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _badge(large ? 190 : 170),
        SizedBox(height: large ? 18 : 12),
        Text(
          'Game day starts here.',
          textAlign: TextAlign.center,
          style:
              (large ? theme.textTheme.titleMedium : theme.textTheme.bodyLarge)
                  ?.copyWith(
                    color: _Court.line.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w500,
                  ),
        ),
      ],
    );
  }

  Widget _buildHero(ThemeData theme) {
    return Container(
      decoration: _heroDecoration,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.7,
              child: Image.asset(
                TeamPhotos.ballInHands,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                excludeFromSemantics: true,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.9,
                  colors: [
                    _Court.floor.withValues(alpha: 0.15),
                    _Court.floor.withValues(alpha: 0.7),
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
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _heroContent(theme, large: false),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroPanel(ThemeData theme) {
    return Container(
      decoration: _heroDecoration,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.7,
              child: Image.asset(
                TeamPhotos.ballInHands,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                excludeFromSemantics: true,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.9,
                  colors: [
                    _Court.floor.withValues(alpha: 0.15),
                    _Court.floor.withValues(alpha: 0.7),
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
              padding: const EdgeInsets.all(32),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _heroContent(theme, large: true),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // Login form
  // --------------------------------------------------

  Widget _buildForm(ThemeData theme) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Welcome back',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: _Court.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sign in to see your team, schedule and updates.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: _Court.muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),

            AnimatedBuilder(
              animation: _shakeController,
              builder: (context, child) {
                final t = _shakeController.value;
                // Three quick wobbles that settle down.
                final dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
                return Transform.translate(offset: Offset(dx, 0), child: child);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Email or phone number.
                  LabeledField(
                    label: 'Email or phone number',
                    child: TextFormField(
                      controller: _identifierController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [
                        AutofillHints.username,
                        AutofillHints.email,
                        AutofillHints.telephoneNumber,
                      ],
                      decoration: _fieldDecoration(
                        hint: 'Email or +1 ${UsPhone.example}',
                        icon: Icons.person_outline,
                      ),
                      validator: _validateIdentifier,
                      onChanged: (_) => _clearErrorHint(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Password.
                  LabeledField(
                    label: 'Password',
                    child: TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _signIn(),
                      onChanged: (_) => _clearErrorHint(),
                      decoration: _fieldDecoration(
                        hint: 'Enter your password',
                        icon: Icons.lock_outline,
                        suffix: IconButton(
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: _Court.hint,
                            size: 22,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }

                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Friendly hint after a failed sign in; slides down into view.
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, -0.35),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _errorHint == null
                    ? const SizedBox(width: double.infinity)
                    : _SignInHint(
                        key: ValueKey(_errorHint),
                        message: _errorHint!,
                      ),
              ),
            ),

            // Forgot password.
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isLoading ? null : _goToForgotPassword,
                style: TextButton.styleFrom(
                  foregroundColor: _Court.orangeDark,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                ),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),

            const SizedBox(height: 4),

            // Sign in button.
            SizedBox(
              key: _signInButtonKey,
              height: 48,
              child: FilledButton(
                onPressed: _isLoading || _signedIn ? null : _signIn,
                style: FilledButton.styleFrom(
                  backgroundColor: _Court.orange,
                  foregroundColor: AppColors.onPrimary,
                  disabledBackgroundColor: _Court.orange.withValues(alpha: 0.6),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _signedIn
                    ? const Icon(Icons.check_rounded, size: 28)
                    : _isLoading && _arrowController.isCompleted
                    ? SizedBox(
                        height: 22,
                        width: 33,
                        child: RubberBandLoader(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.sports_basketball, size: 20),
                          const SizedBox(width: 10),
                          const Text(
                            'Sign in',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 10),
                          // The arrow flies off to the right when tapped.
                          AnimatedBuilder(
                            animation: _arrowController,
                            builder: (context, child) {
                              final t = Curves.easeInCubic.transform(
                                _arrowController.value,
                              );
                              return Opacity(
                                opacity: 1 - t,
                                child: Transform.translate(
                                  offset: Offset(48 * t, 0),
                                  child: child,
                                ),
                              );
                            },
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 10),

            // Face ID sign in.
            SizedBox(
              height: 46,
              child: OutlinedButton.icon(
                onPressed: _isLoading || _signedIn ? null : _continueWithFaceId,
                style: OutlinedButton.styleFrom(
                  foregroundColor: _Court.ink,
                  backgroundColor: _Court.field,
                  side: BorderSide(color: _Court.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: Icon(Icons.face_retouching_natural, color: _Court.orange),
                label: const Text(
                  'Continue with Face ID',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // "or continue with" divider.
            Row(
              children: [
                Expanded(child: Divider(color: _Court.border)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or continue with',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: _Court.muted,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: _Court.border)),
              ],
            ),

            const SizedBox(height: 12),

            // Social sign in.
            Row(
              children: [
                for (final (name, icon) in <(String, Widget)>[
                  ('Google', const GoogleLogo(size: 20)),
                  (
                    'Apple',
                    FaIcon(FontAwesomeIcons.apple, size: 19, color: _Court.ink),
                  ),
                  (
                    'Facebook',
                    const FaIcon(
                      FontAwesomeIcons.facebook,
                      size: 19,
                      color: Color(0xFF1877F2),
                    ),
                  ),
                  (
                    'X',
                    FaIcon(
                      FontAwesomeIcons.xTwitter,
                      size: 19,
                      color: _Court.ink,
                    ),
                  ),
                ]) ...[
                  if (name != 'Google') const SizedBox(width: 12),
                  Expanded(
                    child: _SocialButton(
                      label: 'Continue with $name',
                      icon: icon,
                      onTap: _isLoading
                          ? null
                          : () => _continueWithSocial(name),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 10),

            // Registration link.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'New to the team?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _Court.muted,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _isLoading ? null : _goToRegister,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(
                    'Create account',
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
      ),
    );
  }
}

// --------------------------------------------------
// Basketball court background painter
// --------------------------------------------------

/// The friendly message under the fields when sign in fails.
class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: 44,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: _Court.field,
            side: BorderSide(color: _Court.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: icon,
        ),
      ),
    );
  }
}

class _SignInHint extends StatelessWidget {
  const _SignInHint({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.error.withValues(alpha: 0.45)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: AppColors.error,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _Court.line.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final keyWidth = math.min(math.min(w * 0.38, 190.0), h * 0.7);

    final keyHeight = h * 0.78;

    canvas.drawRect(
      Rect.fromLTWH(cx - keyWidth / 2, 0, keyWidth, keyHeight),
      paint,
    );

    canvas.drawCircle(Offset(cx, keyHeight), keyWidth / 2, paint);

    final basket = Offset(cx, h * 0.08);

    final radius = math.min(math.min(w * 0.46, 260.0), h * 1.3);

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
