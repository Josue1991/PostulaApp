import 'package:flutter/foundation.dart';

/// Configuration shared by all adapters and presentation screens.
///
/// Override it at runtime with:
/// `flutter run -d <device> --dart-define=API_BASE_URL=http://10.0.2.2:8000`
class AppConfig {
  const AppConfig._();

  static String get apiBaseUrl {
    const configuredUrl = String.fromEnvironment('API_BASE_URL');
    if (configuredUrl.isNotEmpty) return configuredUrl;
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }
}
