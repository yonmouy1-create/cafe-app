import 'package:flutter/foundation.dart' show kIsWeb;

/// Base URL of the Laravel `cafe-api` (must end with `/api`).
///
/// Chrome / Edge (web), Windows, iOS simulator: http://localhost:8000/api
/// Android emulator -> host machine:            http://10.0.2.2:8000/api
/// Real phone on the same Wi-Fi:                http://<your-pc-ip>:8000/api
///
/// Override without editing code:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000/api
class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) return 'http://localhost:8000/api';
    // Android emulator default; use --dart-define for other targets.
    return 'http://10.0.2.2:8000/api';
  }
}
