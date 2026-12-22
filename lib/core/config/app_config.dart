/// Global app configuration. Data always comes from the API.
class AppConfig {
  const AppConfig._();

  /// Change this one constant when switching environments.
  static const String baseUrl = 'https://testing-cljx.onrender.com/api/v1';

  /// Keep in sync with `version:` in pubspec.yaml (name part before `+`).
  static const String appVersion = '1.0.0';
}
