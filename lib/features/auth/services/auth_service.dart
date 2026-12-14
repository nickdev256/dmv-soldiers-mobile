
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // --------------------------------------------------
  // Current authentication state
  // --------------------------------------------------

  User? get currentUser => _supabase.auth.currentUser;

  Session? get currentSession => _supabase.auth.currentSession;

  bool get isAuthenticated => currentSession != null;

  Stream<AuthState> get authStateChanges =>
      _supabase.auth.onAuthStateChange;

  // --------------------------------------------------
  // Helpers
  // --------------------------------------------------

  String _normalizePhone(String value) {
    var phone = value.trim();

    if (phone.startsWith('00')) {
      phone = '+${phone.substring(2)}';
    }

    return phone.replaceAll(RegExp(r'[\s\-().]'), '');
  }

  // --------------------------------------------------
  // Registration with email
  // --------------------------------------------------

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = _normalizePhone(phone);

    if (cleanName.isEmpty) {
      throw const AuthException('Full name is required.');
    }

    if (cleanEmail.isEmpty) {
      throw const AuthException('Email address is required.');
    }

    if (password.isEmpty) {
      throw const AuthException('Password is required.');
    }

    return _supabase.auth.signUp(
      email: cleanEmail,
      password: password,
      data: {
        'full_name': cleanName,
        'phone': cleanPhone,
      },
    );
  }

  // --------------------------------------------------
  // Registration with phone number
  // --------------------------------------------------

  Future<AuthResponse> registerWithPhone({
    required String fullName,
    required String phone,
    required String password,
    String? email,
  }) async {
    final cleanName = fullName.trim();
    final normalizedPhone = _normalizePhone(phone);
    final cleanEmail = email?.trim().toLowerCase();

    if (cleanName.isEmpty) {
      throw const AuthException('Full name is required.');
    }

    if (!RegExp(r'^\+[1-9][0-9]{7,14}$')
        .hasMatch(normalizedPhone)) {
      throw const AuthException(
        'Enter a valid international phone number.',
      );
    }

    if (password.isEmpty) {
      throw const AuthException('Password is required.');
    }

    return _supabase.auth.signUp(
      phone: normalizedPhone,
      password: password,
      data: {
        'full_name': cleanName,
        if (cleanEmail != null && cleanEmail.isNotEmpty)
          'email': cleanEmail,
      },
    );
  }

  // --------------------------------------------------
  // Login with email or phone number
  // --------------------------------------------------

  Future<AuthResponse> signIn({
    String? email,
    String? phone,
    required String password,
  }) async {
    final cleanEmail = email?.trim().toLowerCase();
    final cleanPhone =
    phone == null ? null : _normalizePhone(phone);

    final hasEmail = cleanEmail != null && cleanEmail.isNotEmpty;
    final hasPhone = cleanPhone != null && cleanPhone.isNotEmpty;

    if (hasEmail == hasPhone) {
      throw const AuthException(
        'Provide either an email address or a phone number.',
      );
    }

    if (password.isEmpty) {
      throw const AuthException('Password is required.');
    }

    if (hasPhone &&
        !RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(cleanPhone)) {
      throw const AuthException(
        'Enter a valid international phone number.',
      );
    }

    return _supabase.auth.signInWithPassword(
      email: hasEmail ? cleanEmail : null,
      phone: hasPhone ? cleanPhone : null,
      password: password,
    );
  }

  // --------------------------------------------------
  // Email registration OTP verification
  // --------------------------------------------------

  Future<AuthResponse> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    return _supabase.auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: token.trim(),
      type: OtpType.signup,
    );
  }

  // --------------------------------------------------
  // Phone registration OTP verification
  // --------------------------------------------------

  Future<AuthResponse> verifyPhoneOtp({
    required String phone,
    required String token,
  }) async {
    return _supabase.auth.verifyOTP(
      phone: _normalizePhone(phone),
      token: token.trim(),
      type: OtpType.sms,
    );
  }

  // --------------------------------------------------
  // Resend email registration OTP
  // --------------------------------------------------

  Future<void> resendEmailOtp({
    required String email,
  }) async {
    await _supabase.auth.resend(
      email: email.trim().toLowerCase(),
      type: OtpType.signup,
    );
  }

  // --------------------------------------------------
  // Resend phone registration OTP
  // --------------------------------------------------

  Future<void> resendPhoneOtp({
    required String phone,
  }) async {
    await _supabase.auth.resend(
      phone: _normalizePhone(phone),
      type: OtpType.sms,
    );
  }

  // --------------------------------------------------
  // Password recovery through email
  // --------------------------------------------------

  Future<void> forgotPassword({
    required String email,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail.isEmpty) {
      throw const AuthException('Email address is required.');
    }

    await _supabase.auth.resetPasswordForEmail(cleanEmail);
  }

  // --------------------------------------------------
  // Resend password recovery email
  // --------------------------------------------------

  Future<void> resendPasswordRecoveryOtp({
    required String email,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail.isEmpty) {
      throw const AuthException('Email address is required.');
    }

    await _supabase.auth.resetPasswordForEmail(cleanEmail);
  }

  // --------------------------------------------------
  // Verify email password recovery OTP
  // --------------------------------------------------

  Future<AuthResponse> verifyPasswordResetOtp({
    required String email,
    required String token,
  }) async {
    return _supabase.auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: token.trim(),
      type: OtpType.recovery,
    );
  }

  // --------------------------------------------------
  // Update password after recovery verification
  // --------------------------------------------------

  Future<UserResponse> resetPassword({
    required String newPassword,
  }) async {
    if (currentSession == null) {
      throw const AuthException(
        'Your recovery session has expired. Please request a new code.',
      );
    }

    if (newPassword.length < 8) {
      throw const AuthException(
        'Your password must contain at least 8 characters.',
      );
    }

    return _supabase.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  // --------------------------------------------------
  // Update current user's profile metadata
  // --------------------------------------------------

  Future<UserResponse> updateProfile({
    String? fullName,
    String? phone,
  }) async {
    if (currentUser == null) {
      throw const AuthException(
        'You must be signed in to update your profile.',
      );
    }

    final Map<String, dynamic> attributes = {};

    if (fullName != null) {
      final cleanName = fullName.trim();

      if (cleanName.isEmpty) {
        throw const AuthException(
          'Full name cannot be empty.',
        );
      }

      attributes['full_name'] = cleanName;
    }

    if (phone != null) {
      final normalizedPhone = _normalizePhone(phone);

      if (!RegExp(r'^\+[1-9][0-9]{7,14}$')
          .hasMatch(normalizedPhone)) {
        throw const AuthException(
          'Enter a valid international phone number.',
        );
      }

      attributes['phone'] = normalizedPhone;
    }

    if (attributes.isEmpty) {
      throw const AuthException(
        'There are no profile changes to save.',
      );
    }

    return _supabase.auth.updateUser(
      UserAttributes(data: attributes),
    );
  }

  // --------------------------------------------------
  // Sign out
  // --------------------------------------------------

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
