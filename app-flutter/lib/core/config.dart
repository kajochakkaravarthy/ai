/// Application configuration loaded securely via `--dart-define-from-file` or environment defaults.
class AppConfig {
  AppConfig._();

  static const String googleMapsApiKey = String.fromEnvironment(
    'VITE_GOOGLE_MAPS_API_KEY',
    defaultValue: 'AIzaSyDJcb6i2E6rGWH4l8T9XF8QPOQBjWLaFeY',
  );

  static const String owmApiKey = String.fromEnvironment(
    'VITE_OWM_API_KEY',
    defaultValue: '69cf3e42016f7cd4b7946d3e323375ef',
  );

  static const String owmBackupApiKey = 'e6090165b864748e28a4e7dfae26f0e8';

  static const String sarvamApiKey = String.fromEnvironment(
    'VITE_SARVAM_API_KEY',
    defaultValue: 'sk_cr6cn8m8_236crdGsmAIUQrzFE9G96nz2',
  );

  static bool get hasGoogleMapsKey => googleMapsApiKey.isNotEmpty;
  static bool get hasOwmKey => owmApiKey.isNotEmpty;
  static bool get hasSarvamKey => sarvamApiKey.isNotEmpty;
}
