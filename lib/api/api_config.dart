import 'package:flutter/foundation.dart';

/// URL base de la API REST de KitSana (`/api/v1`).
/// Sobrescribe en compilación o ejecución con:
///   flutter build apk --release --dart-define=API_URL=https://backend-kitsana.onrender.com/api/v1
class ApiConfig {
  static const String _defaultRenderUrl = 'https://backend-kitsana.onrender.com/api/v1';

  static String get baseUrl {
    const definida = String.fromEnvironment('API_URL');
    if (definida.isNotEmpty) return definida;
    if (kIsWeb) return _defaultRenderUrl;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      default:
        return _defaultRenderUrl;
    }
  }
}
