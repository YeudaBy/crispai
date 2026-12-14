/// Build-time configuration: `flutter run --dart-define=API_BASE_URL=https://…`.
class AppConfig {
  const AppConfig._();

  /// The API origin (no trailing slash, no `/v1`). Defaults to the staging deployment.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://crispai.yeudaby.com',
  );

  /// The public web origin, used for share links. This is the app host: the bare
  /// `crispai.yeudaby.com` is the landing page and only redirects other paths here.
  static const webBaseUrl = String.fromEnvironment(
    'WEB_BASE_URL',
    defaultValue: 'https://app.crispai.yeudaby.com',
  );

  /// The app's version name, such as `0.1.52`, set by the release build. `dev` elsewhere.
  static const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');

  /// The Google OAuth *web* client ID. On Android, Google issues ID tokens for this audience
  /// (the Android client is matched by package name and signing certificate).
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '525274055415-p930cp7fd3e6pu6gmjeprl0em2a02gn2.apps.googleusercontent.com',
  );
}
