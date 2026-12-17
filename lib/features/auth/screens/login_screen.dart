
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../services/auth_service.dart';
import '../../../shared/utils/us_phone.dart';
import '../../../shared/widgets/photo_header.dart';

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
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _dropStarted = false;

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
        queryParameters: from == null || from.isEmpty
            ? null
            : {'from': from},
      ).toString(),
    );
  }

  void _goToForgotPassword() {
    final from = _requestedDestination;

    context.go(
      Uri(
        path: Routes.forgotPassword,
        queryParameters: from == null || from.isEmpty
            ? null
            : {'from': from},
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
    _dropController.dispose();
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

  Future<void> _signIn() async {
    if (_isLoading) return;

    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    final identifier = _identifierController.text.trim();
    final isEmail = _isEmail;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _authService.signIn(
        email: isEmail ? identifier : null,
        phone: isEmail ? null : _normalizePhoneNumber(identifier),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (response.user == null || response.session == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sign in was not completed. Please try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );

        return;
      }

      // Return the user to the protected page they originally selected.
      // If there is no valid destination, return to Home.
      _goToDestination();
    } on AuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to sign in. Check your internet connection and try again.',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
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
      prefixIcon: Icon(icon, color: _Court.hint, size: 22),
      suffixIcon: suffix,
      filled: true,
      fillColor: _Court.field,
      isDense: true,
      errorMaxLines: 2,
      contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 14),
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
                    vPad: 24,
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
        _badge(large ? 190 : 150),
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
            const SizedBox(height: 22),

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
              ),
            ),

            const SizedBox(height: 16),

            // Password.
            LabeledField(
              label: 'Password',
              child: TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _signIn(),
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

            const SizedBox(height: 8),

            // Sign in button.
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: _isLoading ? null : _signIn,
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
                  width: 22,
                  child: CircularProgressIndicator(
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
                      'Sign in',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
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
