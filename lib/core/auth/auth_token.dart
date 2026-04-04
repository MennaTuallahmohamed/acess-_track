import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists JWT from `POST /auth/login`.
class AuthToken {
  AuthToken._();
  static const _key = 'access_track_access_token';
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<void> save(String token) =>
      _storage.write(key: _key, value: token);

  static Future<String?> read() => _storage.read(key: _key);

  static Future<void> clear() => _storage.delete(key: _key);
}
