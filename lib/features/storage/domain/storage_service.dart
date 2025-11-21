import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// StorageService
///
/// MODEL / DATA layer for the storage feature.
/// - "Insecure" storage uses SharedPreferences (plain text).
/// - "Secure" storage uses FlutterSecureStorage (Keychain / Keystore).
///
/// This lets us show a clear contrast in the UI while keeping
/// all plugin-specific code out of the ViewModel.
class StorageService {
  static const _insecureKey = 'insecure_demo_token';
  static const _secureKey = 'secure_demo_token';

  final FlutterSecureStorage _secureStorage;

  StorageService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
      const FlutterSecureStorage(
        aOptions: AndroidOptions(
          encryptedSharedPreferences: true,
        ),
      );

  // ---------------- INSECURE (SharedPreferences) ----------------

  Future<void> saveInsecure(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_insecureKey, value);
  }

  Future<String?> readInsecure() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_insecureKey);
  }

  Future<void> clearInsecure() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_insecureKey);
  }

  // ---------------- SECURE (FlutterSecureStorage) ----------------

  Future<void> saveSecure(String value) async {
    await _secureStorage.write(key: _secureKey, value: value);
  }

  Future<String?> readSecure() async {
    return _secureStorage.read(key: _secureKey);
  }

  Future<void> clearSecure() async {
    await _secureStorage.delete(key: _secureKey);
  }
}
