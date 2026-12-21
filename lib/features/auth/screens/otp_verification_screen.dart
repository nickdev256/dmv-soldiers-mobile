import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../../../shared/widgets/photo_header.dart';
import '../widgets/auth_photo_header.dart';
import '../widgets/otp_input.dart';
import '../widgets/auth_step_header.dart';
import '../../../shared/widgets/rubber_band_loader.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.purpose = 'password-reset',
    this.from,
  });

  final String email;
  final String purpose;

  /// Protected destination the user originally attempted to access.
  final String? from;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final AuthService _authService = AuthService();

  String _otp = '';

  bool _isLoading = false;
  bool _isResending = false;

  String get _cleanEmail => widget.email.trim().toLowerCase();

  bool get _isRegistration =>
      widget.purpose == 'register' || widget.purpose == 'signup';

  String get _screenTitle =>
      _isRegistration ? 'Verify your email' : 'Check your email';

  String get _description => _isRegistration
      ? 'Enter the 6-digit code we sent to activate your account.'
      : 'Enter the 6-digit code we sent to reset your password.';

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.error : null,
      ),
    );
  }

  // --------------------------------------------------
  // Navigation
  // --------------------------------------------------

  void _goToLogin() {
    final from = widget.from;

    context.go(
      Uri(
        path: Routes.signIn,
        queryParameters: from == null || from.isEmpty ? null : {'from': from},
      ).toString(),
    );
  }

  void _goToDestination() {
    context.go(safeProtectedDestination(widget.from));
  }

  // --------------------------------------------------
  // OTP verification
  // --------------------------------------------------

  Future<void> _verifyOtp() async {
    if (_isLoading || _isResending) return;

    if (_otp.length != 6) {
      _showMessage('Please enter the complete 6-digit code.', isError: true);
      return;
    }

    if (_cleanEmail.isEmpty) {
      _showMessage(
        'Email address is missing. Please start again.',
        isError: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      if (_isRegistration) {
        final response = await _authService.verifyEmailOtp(
          email: _cleanEmail,
          token: _otp,
        );

        if (!mounted) return;

        if (response.user == null) {
          _showMessage(
            'Email verification could not be completed. Please try again.',
            isError: true,
          );
          return;
        }

        if (response.session != null) {
          // Verification created a session, so return the user
          // to the protected page they originally selected.
          _goToDestination();
        } else {
          // Email is verified, but Supabase did not create a session.
          // Continue through login and preserve the destination.
          _showMessage('Your email has been verified successfully.');
          _goToLogin();
        }
      } else {
        final response = await _authService.verifyPasswordResetOtp(
          email: _cleanEmail,
          token: _otp,
        );

        if (!mounted) return;

        if (response.session == null) {
          _showMessage(
            'Verification was unsuccessful. Please try again.',
            isError: true,
          );
          return;
        }

        context.go(
          Uri(
            path: Routes.resetPassword,
            queryParameters: {'email': _cleanEmail},
          ).toString(),
        );
      }
    } on AuthException catch (e) {
      _showMessage(e.message, isError: true);
    } catch (e) {
      _showMessage(
        'Unable to verify the code. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // --------------------------------------------------
  // Resend OTP
  // --------------------------------------------------

  Future<void> _resendOtp() async {
    if (_isResending || _isLoading) return;

    if (_cleanEmail.isEmpty) {
      _showMessage(
        'Email address is missing. Please start again.',
        isError: true,
      );
      return;
    }

    setState(() => _isResending = true);

    try {
      if (_isRegistration) {
        await _authService.resendEmailOtp(email: _cleanEmail);
      } else {
        await _authService.resendPasswordRecoveryOtp(email: _cleanEmail);
      }

      if (!mounted) return;

      setState(() => _otp = '');

      _showMessage('A new verification code has been sent to your email.');
    } on AuthException catch (e) {
      _showMessage(e.message, isError: true);
    } catch (e) {
      _showMessage(
        'Unable to resend the code. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  // --------------------------------------------------
  // Main screen
  // --------------------------------------------------

  // This screen is opened with `go`, so there is usually nothing to pop:
  // fall back to the screen that sent the code.
  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(_isRegistration ? Routes.register : Routes.forgotPassword);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isBusy = _isLoading || _isResending;

    final photoHeight = authPhotoHeight(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        // The photo is dark, so the clock and battery stay white.
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          onPressed: isBusy ? null : _goBack,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: photoHeight,
            child: const AuthPhotoHeader(image: TeamPhotos.ballOnCourt),
          ),
          SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(26, photoHeight - 64, 26, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthStepHeader(
                        step: _isRegistration ? null : 2,
                        icon: _isRegistration
                            ? Icons.mark_email_read_outlined
                            : Icons.pin_outlined,
                        title: _screenTitle,
                        message: _description,
                        highlight: _cleanEmail,
                      ),

                      const SizedBox(height: 34),

                      Text('6-digit code', style: theme.textTheme.labelLarge),

                      const SizedBox(height: 16),

                      OtpInput(
                        length: 6,
                        onChanged: (value) {
                          setState(() => _otp = value);
                        },
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        height: 54,
                        child: FilledButton(
                          onPressed: isBusy ? null : _verifyOtp,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 33,
                                  child: RubberBandLoader(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _isRegistration
                                          ? 'Verify email'
                                          : 'Verify code',
                                    ),
                                    const SizedBox(width: 10),
                                    const Icon(Icons.arrow_forward_rounded),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              "Didn't receive the code?",
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          TextButton(
                            onPressed: isBusy ? null : _resendOtp,
                            child: _isResending
                                ? const SizedBox(
                                    height: 16,
                                    width: 24,
                                    child: RubberBandLoader(strokeWidth: 2),
                                  )
                                : const Text('Resend'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      TextButton(
                        onPressed: isBusy ? null : _goToLogin,
                        child: const Text('Back to login'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
