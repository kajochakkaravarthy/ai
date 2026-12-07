/// Application configuration loaded via `--dart-define` or `--dart-define-from-file`.
/// Keep secrets out of source control; pass keys via `config.json` (gitignored)
/// or `--dart-define`, or route protected services through a backend proxy.
class AppConfig {
  AppConfig._();

  static const String _googleKeyPrimary = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  static const String _googleKeyLegacy = String.fromEnvironment(
    'VITE_GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  /// Google Maps / Street View API key (never hardcoded in source control).
  static String get googleMapsApiKey =>
      _googleKeyPrimary.isNotEmpty ? _googleKeyPrimary : _googleKeyLegacy;

  static const String owmApiKey = String.fromEnvironment(
    'VITE_OWM_API_KEY',
    defaultValue: '',
  );

  static const String owmBackupApiKey = String.fromEnvironment(
    'OWM_BACKUP_API_KEY',
    defaultValue: '',
  );

  static const String sarvamApiKey = String.fromEnvironment(
    'VITE_SARVAM_API_KEY',
    defaultValue: '',
  );

  /// Optional backend proxy base URL (e.g. `http://localhost:8787`) that injects
  /// server-side `EOSDA_API_KEY` and `GOOGLE_MAPS_API_KEY` without exposing keys
  /// to browser or mobile clients.
  static const String terrainProxyBaseUrl = String.fromEnvironment(
    'TERRAIN_PROXY_URL',
    defaultValue: '',
  );

  /// Optional explicit slope raster tile template URL
  /// (e.g. `http://localhost:8787/api/slope/{z}/{x}/{y}.png` or a self-hosted
  /// GDAL DEM slope tile server). When empty, the app uses free public AWS
  /// Terrarium DEM tiles (`elevation-tiles-prod`) to compute slope tiles locally.
  static const String slopeTileUrlTemplate = String.fromEnvironment(
    'SLOPE_TILE_URL_TEMPLATE',
    defaultValue: '',
  );

  /// Optional dedicated Street View proxy base URL (defaults to [terrainProxyBaseUrl]).
  static const String _streetViewProxyOverride = String.fromEnvironment(
    'STREET_VIEW_PROXY_URL',
    defaultValue: '',
  );

  static String get streetViewProxyBaseUrl =>
      _streetViewProxyOverride.isNotEmpty
          ? _streetViewProxyOverride
          : terrainProxyBaseUrl;

  /// True when slope tiles are served via an EOSDA / custom tile endpoint
  /// instead of the built-in public AWS Terrarium DEM renderer.
  static bool get usesExternalSlopeTileEndpoint =>
      slopeTileUrlTemplate.isNotEmpty || terrainProxyBaseUrl.isNotEmpty;

  static String get effectiveSlopeTileTemplate {
    if (slopeTileUrlTemplate.isNotEmpty) return slopeTileUrlTemplate;
    if (terrainProxyBaseUrl.isNotEmpty) {
      final base = terrainProxyBaseUrl.endsWith('/')
          ? terrainProxyBaseUrl.substring(0, terrainProxyBaseUrl.length - 1)
          : terrainProxyBaseUrl;
      return '$base/api/slope/{z}/{x}/{y}.png';
    }
    return '';
  }

  static bool get hasGoogleMapsKey => googleMapsApiKey.isNotEmpty;
  static bool get hasStreetViewAccess =>
      hasGoogleMapsKey || streetViewProxyBaseUrl.isNotEmpty;
  static bool get hasOwmKey => owmApiKey.isNotEmpty;
  static bool get hasSarvamKey => sarvamApiKey.isNotEmpty;
}
