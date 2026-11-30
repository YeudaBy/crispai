/// Build-time configuration: `flutter run --dart-define=API_BASE_URL=https://…`.
class AppConfig {
  const AppConfig._();

  /// The API origin (no trailing slash, no `/v1`). Defaults to the staging deployment.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://crispai.yeudaby.com:8443',
  );

  /// The public web origin, used for share links.
  static const webBaseUrl = String.fromEnvironment('WEB_BASE_URL', defaultValue: apiBaseUrl);
}
