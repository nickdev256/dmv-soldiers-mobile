import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// The login Face ID unlocks: what the fan typed to sign in.
class SavedLogin {
  const SavedLogin({required this.identifier, required this.password});

  final String identifier;
  final String password;
}

/// Face ID (or the phone's fingerprint / face unlock on Android) sign-in.
///
/// After a fan signs in with their password, the login is kept in the
/// phone's secure storage (the iOS Keychain / Android Keystore), on this
/// device only. "Continue with Face ID" asks the phone to confirm it is
/// them, then signs in with that saved login.
class FaceIdService {
  FaceIdService({LocalAuthentication? auth, FlutterSecureStorage? storage})
    : _auth = auth ?? LocalAuthentication(),
      _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.unlocked_this_device,
            ),
          );

  final LocalAuthentication _auth;
  final FlutterSecureStorage _storage;

  static const _identifierKey = 'face_id_identifier';
  static const _passwordKey = 'face_id_password';

  /// Whether this phone has Face ID / biometrics set up.
  Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      return await _auth.isDeviceSupported() && await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  Future<bool> hasSavedLogin() async {
    try {
      return await _storage.read(key: _identifierKey) != null;
    } catch (_) {
      return false;
    }
  }

  /// Keeps the login for Face ID next time. Quietly does nothing when the
  /// phone has no Face ID or storage is unavailable.
  Future<void> saveLogin({
    required String identifier,
    required String password,
  }) async {
    if (!await isAvailable()) return;
    try {
      await _storage.write(key: _identifierKey, value: identifier);
      await _storage.write(key: _passwordKey, value: password);
    } catch (_) {
      // Not saved: Face ID just won't be offered a login next time.
    }
  }

  Future<void> clearSavedLogin() async {
    try {
      await _storage.delete(key: _identifierKey);
      await _storage.delete(key: _passwordKey);
    } catch (_) {}
  }

  /// Asks the phone to confirm it is the fan, then hands back the saved
  /// login. Returns null if they cancel or Face ID does not match.
  Future<SavedLogin?> unlock() async {
    final bool ok;
    try {
      ok = await _auth.authenticate(
        localizedReason: 'Sign in to DMV Soldiers',
        biometricOnly: true,
      );
    } catch (_) {
      return null;
    }
    if (!ok) return null;

    try {
      final identifier = await _storage.read(key: _identifierKey);
      final password = await _storage.read(key: _passwordKey);
      if (identifier == null || password == null) return null;
      return SavedLogin(identifier: identifier, password: password);
    } catch (_) {
      return null;
    }
  }
}
