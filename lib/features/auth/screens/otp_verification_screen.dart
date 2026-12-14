
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../widgets/otp_input.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.purpose = 'password-reset',
  });

  final String email;
  final String purpose;

  @override
  State<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState
    extends State<OtpVerificationScreen> {
  final AuthService _authService = AuthService();

  String _otp = '';

  bool _isLoading = false;
  bool _isResending = false;

  bool get _isRegistration =>
      widget.purpose == 'register' ||
          widget.purpose == 'signup';

  String get _screenTitle =>
      _isRegistration ? 'VERIFY YOUR EMAIL' : 'VERIFY YOUR IDENTITY';

  String get _description => _isRegistration
      ? 'Enter the verification code sent to your email to activate your account.'
      : 'Enter the verification code sent to your email to reset your password.';

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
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
  // OTP verification
  // --------------------------------------------------

  Future<void> _verifyOtp() async {
    if (_isLoading || _isResending) return;

    if (_otp.length != 6) {
      _showMessage(
        'Please enter the complete 6-digit code.',
        isError: true,
      );
      return;
    }

    if (widget.email.trim().isEmpty) {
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
          email: widget.email,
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

        _showMessage('Your email has been verified successfully.');

        // Supabase may create an authenticated session after
        // successful signup verification.
        if (response.session != null) {
          context.go(Routes.home);
        } else {
          context.go(Routes.signIn);
        }
      } else {
        final response =
        await _authService.verifyPasswordResetOtp(
          email: widget.email,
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

        // A recovery session is now available for updating
        // the user's password.
        context.go(
          Uri(
            path: Routes.resetPassword,
            queryParameters: {
              'email': widget.email.trim(),
            },
          ).toString(),
        );
      }
    } on AuthException catch (e) {
      _showMessage(
        e.message,
        isError: true,
      );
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

    if (widget.email.trim().isEmpty) {
      _showMessage(
        'Email address is missing. Please start again.',
        isError: true,
      );
      return;
    }

    setState(() => _isResending = true);

    try {
      if (_isRegistration) {
        await _authService.resendEmailOtp(
          email: widget.email,
        );
      } else {
        await Supabase.instance.client.auth.resend(
          email: widget.email.trim(),
          type: OtpType.recovery,
        );
      }

      if (!mounted) return;

      setState(() => _otp = '');

      _showMessage(
        'A new verification code has been sent to your email.',
      );
    } on AuthException catch (e) {
      _showMessage(
        e.message,
        isError: true,
      );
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 26,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 440,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 76,
                    width: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primaryFixed,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      _isRegistration
                          ? Icons.mark_email_read_outlined
                          : Icons.lock_reset_outlined,
                      size: 38,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 32),

                  Text(
                    _screenTitle,
                    style: theme.textTheme.displaySmall,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    _description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    widget.email,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 34),

                  Text(
                    'ENTER 6-DIGIT CODE',
                    style: theme.textTheme.labelLarge,
                  ),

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
                      onPressed:
                      _isLoading || _isResending
                          ? null
                          : _verifyOtp,
                      child: _isLoading
                          ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Row(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          Text(
                            _isRegistration
                                ? 'VERIFY EMAIL'
                                : 'VERIFY CODE',
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.arrow_forward_rounded,
                          ),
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
                        onPressed:
                        _isResending || _isLoading
                            ? null
                            : _resendOtp,
                        child: _isResending
                            ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                            : const Text('Resend'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: _isLoading || _isResending
                        ? null
                        : () => context.go(Routes.signIn),
                    child: const Text('Back to login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
