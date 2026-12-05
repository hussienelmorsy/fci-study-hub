// lib/core/services/token_store.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the authentication token in the platform keystore (Keychain /
/// EncryptedSharedPreferences) instead of plain SharedPreferences, where any
/// backup or rooted device could read it.
///
/// A token written by an older build is migrated on first read and removed
/// from SharedPreferences.
class TokenStore {
  TokenStore._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _key = 'auth_token';
  static const String _legacyKey = 'token';

  static Future<void> save(String token) async {
    await _storage.write(key: _key, value: token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_legacyKey);
  }

  static Future<String?> read() async {
    final stored = await _storage.read(key: _key);
    if (stored != null && stored.isNotEmpty) {
      return stored;
    }
    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(_legacyKey);
    if (legacy != null && legacy.isNotEmpty) {
      await save(legacy);
      return legacy;
    }
    return null;
  }

  static Future<void> clear() async {
    await _storage.delete(key: _key);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_legacyKey);
  }
}
