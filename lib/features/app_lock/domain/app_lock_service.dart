import 'dart:io';

import 'package:local_auth/local_auth.dart';

/// Service wrapping LocalAuthentication for MVVM.
///
/// - Checks if biometrics are available.
/// - Triggers biometric / device credential auth.
/// - Handles platform differences.
class AppLockService {
  final LocalAuthentication _auth;

  AppLockService({LocalAuthentication? auth}) : _auth = auth ?? LocalAuthentication();

  Future<bool> canCheckBiometrics() async {
    try {
      if (!Platform.isAndroid && !Platform.isIOS) {
        return false;
      }
      return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      if (!Platform.isAndroid && !Platform.isIOS) {
        return false;
      }

      final didAuthenticate = await _auth.authenticate(
        localizedReason: 'Authenticate to view sensitive information',
        options: const AuthenticationOptions(
          biometricOnly: false, // allow PIN/pattern if available
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
      return didAuthenticate;
    } catch (_) {
      return false;
    }
  }
}
