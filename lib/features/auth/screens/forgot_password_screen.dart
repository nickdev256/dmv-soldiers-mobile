import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../password_strength.dart';
import '../services/auth_service.dart';
import '../widgets/auth_step_header.dart';
import '../../../shared/widgets/rubber_band_loader.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  final AuthService _authService = AuthService();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // Send password recovery OTP
  // --------------------------------------------------

  Future<void> _continue() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.forgotPassword(email: email);

      if (!mounted) return;

      // Open OTP verification after Supabase accepts
      // the password recovery request.
      context.go(
        Uri(
          path: Routes.verifyOtp,
          queryParameters: {'email': email, 'purpose': 'password-reset'},
        ).toString(),
      );
    } on AuthException catch (e) {
      if (!mounted) return;

      _showMessage(_recoveryError(e.message), isError: true);
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Unable to send the recovery code. Please try again.',
        isError: true,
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
  // Messages and error handling
  // --------------------------------------------------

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

  String _recoveryError(String message) {
    final error = message.toLowerCase();

    if (error.contains('rate limit') || error.contains('too many requests')) {
      return 'Too many attempts. Please wait before requesting another code.';
    }

    if (error.contains('network') ||
        error.contains('socket') ||
        error.contains('connection')) {
      return 'Network error. Check your internet connection.';
    }

    if (error.contains('email')) {
      return 'Please check your email address and try again.';
    }

    return 'Unable to process your request. Please try again.';
  }

  // --------------------------------------------------
  // Main screen
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: _isLoading ? null : () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthStepHeader(
                      step: 1,
                      icon: Icons.lock_reset_rounded,
                      title: 'Forgot your password?',
                      message:
                          'Enter the email on your DMV Soldiers account and we will send '
                          'you a 6-digit code to reset it.',
                    ),

                    const SizedBox(height: 34),

                    LabeledField(
                      label: 'Email address',
                      child: TextFormField(
                        controller: _emailController,
                        enabled: !_isLoading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(
                          hintText: 'Enter your registered email',
                          prefixIcon: Icon(
                            Icons.email_outlined,
                            color: AppColors.secondary,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email address';
                          }

                          if (!isValidEmail(value)) {
                            return 'Enter a valid email address';
                          }

                          return null;
                        },
                        onFieldSubmitted: (_) => _continue(),
                      ),
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _isLoading ? null : _continue,
                        child: _isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 33,
                                child: RubberBandLoader(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Send code'),
                                  SizedBox(width: 10),
                                  Icon(Icons.arrow_forward_rounded),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    TextButton(
                      onPressed: _isLoading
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
      ),
    );
  }
}
