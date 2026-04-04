import 'package:flutter/foundation.dart' show kIsWeb;

/// Base URL for the Prisma/Express backend.
/// Override at build time: `--dart-define=API_BASE_URL=http://192.168.1.5:4000`
/// Android emulator → host machine: `http://10.0.2.2:4000`
/// iOS simulator / desktop → usually `http://127.0.0.1:4000`
class ApiConfig {
  static const String _fromEnv = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_fromEnv.isNotEmpty) return _fromEnv;
    if (kIsWeb) return 'http://localhost:4000';
    return 'http://10.0.2.2:4000';
  }
}
