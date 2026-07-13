/// Central configuration for talking to the GradeUp backend.
///
/// The base URL is a compile-time constant so it can be overridden per platform
/// without code changes, e.g.:
///
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api   (Android emulator)
///   flutter run --dart-define=API_BASE_URL=http://localhost:8000/api  (web / desktop / iOS sim)
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api (physical device on LAN)
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api',
  );

  /// Network timeout for a single request.
  static const Duration timeout = Duration(seconds: 10);
}
