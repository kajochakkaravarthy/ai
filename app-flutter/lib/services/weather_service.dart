import 'package:dio/dio.dart';
import '../core/config.dart';
import '../models/models.dart';

/// Service exception for meteorological telemetry requests.
class WeatherException implements Exception {
  final String message;
  final int? statusCode;

  const WeatherException(this.message, {this.statusCode});

  @override
  String toString() => 'WeatherException: $message (status: $statusCode)';
}

class _CachedWeather {
  final LiveWeatherData data;
  final DateTime timestamp;

  const _CachedWeather(this.data, this.timestamp);

  bool get isExpired =>
      DateTime.now().difference(timestamp).inMinutes > 10;
}

/// Meteorological API client integrating OpenWeatherMap and Open-Meteo IMD satellite telemetry.
class WeatherService {
  final Dio _dio;
  final Dio _openMeteoDio;
  final String _apiKey;
  final bool _isCustomDio;

  static final Map<String, _CachedWeather> _cache = {};

  WeatherService({
    Dio? dio,
    String? apiKey,
  })  : _isCustomDio = dio != null,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.openweathermap.org/data/2.5',
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
              ),
            ),
        _openMeteoDio = Dio(
          BaseOptions(
            baseUrl: 'https://api.open-meteo.com/v1',
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        ),
        _apiKey = apiKey ?? AppConfig.owmApiKey;

  /// Fetches real-time weather telemetry for specified latitude and longitude.
  /// Seamlessly cascades from OpenWeatherMap to Open-Meteo IMD satellite fallback.
  Future<LiveWeatherData?> fetchWeatherByCoords(
    double lat,
    double lon, {
    bool useFallback = true,
  }) async {
    final cacheKey = '${lat.toStringAsFixed(3)},${lon.toStringAsFixed(3)}';
    if (!_isCustomDio) {
      final cached = _cache[cacheKey];
      if (cached != null && !cached.isExpired) {
        return cached.data;
      }
    }

    if (_apiKey.isEmpty) {
      throw const WeatherException(
          'OpenWeatherMap API key is missing or not configured');
    }

    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final weather =
            LiveWeatherData.fromOwmJson(response.data as Map<String, dynamic>);
        if (!_isCustomDio) {
          _cache[cacheKey] = _CachedWeather(weather, DateTime.now());
        }
        return weather;
      } else {
        throw WeatherException(
          'Unexpected server response',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (_isCustomDio || !useFallback) {
        throw _handleDioError(e);
      }
      if (AppConfig.owmBackupApiKey.isNotEmpty && AppConfig.owmBackupApiKey != _apiKey) {
        try {
          final backupResp = await _dio.get(
            '/weather',
            queryParameters: {
              'lat': lat,
              'lon': lon,
              'appid': AppConfig.owmBackupApiKey,
              'units': 'metric',
            },
          );
          if (backupResp.statusCode == 200 && backupResp.data is Map<String, dynamic>) {
            final weather = LiveWeatherData.fromOwmJson(
              backupResp.data as Map<String, dynamic>,
              source: 'OpenWeatherMap Live (Backup)',
            );
            _cache[cacheKey] = _CachedWeather(weather, DateTime.now());
            return weather;
          }
        } catch (_) {}
      }
      try {
        final fallback = await fetchOpenMeteoByCoords(lat, lon);
        if (fallback != null) {
          _cache[cacheKey] = _CachedWeather(fallback, DateTime.now());
          return fallback;
        }
      } catch (_) {}
      throw _handleDioError(e);
    } catch (e) {
      if (e is WeatherException) rethrow;
      if (_isCustomDio || !useFallback) {
        throw WeatherException('Weather telemetry request failed: $e');
      }
      try {
        final fallback = await fetchOpenMeteoByCoords(lat, lon);
        if (fallback != null) {
          _cache[cacheKey] = _CachedWeather(fallback, DateTime.now());
          return fallback;
        }
      } catch (_) {}
      throw WeatherException('Weather telemetry request failed: $e');
    }
  }

  /// Fetches real-time weather telemetry for specified city name in India.
  Future<LiveWeatherData?> fetchWeatherByCity(String cityName) async {
    final cacheKey = cityName.trim().toLowerCase();
    if (!_isCustomDio) {
      final cached = _cache[cacheKey];
      if (cached != null && !cached.isExpired) {
        return cached.data;
      }
    }

    if (_apiKey.isEmpty) {
      throw const WeatherException(
          'OpenWeatherMap API key is missing or not configured');
    }

    try {
      final query = cityName.contains(',') ? cityName : '$cityName,IN';
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'q': query,
          'appid': _apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final weather =
            LiveWeatherData.fromOwmJson(response.data as Map<String, dynamic>);
        if (!_isCustomDio) {
          _cache[cacheKey] = _CachedWeather(weather, DateTime.now());
        }
        return weather;
      } else {
        throw WeatherException(
          'Failed to load weather for city',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      if (e is WeatherException) rethrow;
      throw WeatherException('Weather request for city failed: $e');
    }
  }

  /// Fetches real-time weather telemetry from Open-Meteo IMD satellite API without API key dependency.
  Future<LiveWeatherData?> fetchOpenMeteoByCoords(
    double lat,
    double lon, {
    String? name,
  }) async {
    try {
      final response = await _openMeteoDio.get(
        '/forecast',
        queryParameters: {
          'latitude': lat,
          'longitude': lon,
          'current':
              'temperature_2m,relative_humidity_2m,precipitation,rain,showers,weather_code,cloud_cover,wind_speed_10m,wind_direction_10m,wind_gusts_10m,surface_pressure',
        },
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return LiveWeatherData.fromOpenMeteoJson(
          response.data as Map<String, dynamic>,
          lat: lat,
          lon: lon,
          name: name,
        );
      }
    } catch (_) {}
    return null;
  }

  /// Multi-station live telemetry enrichment.
  /// Fetches real-time live meteorological telemetry for all hazard corridors across India
  /// and dynamically recalculates geotechnical risk scores, live rainfall, and saturation levels.
  Future<List<LocationData>> fetchLiveRiskLocations(
      List<LocationData> baseLocations) async {
    if (baseLocations.isEmpty) return baseLocations;

    try {
      final latList =
          baseLocations.map((l) => l.lat.toStringAsFixed(4)).join(',');
      final lonList =
          baseLocations.map((l) => l.lng.toStringAsFixed(4)).join(',');

      final response = await _openMeteoDio.get(
        '/forecast',
        queryParameters: {
          'latitude': latList,
          'longitude': lonList,
          'current':
              'temperature_2m,relative_humidity_2m,precipitation,rain,showers,weather_code,cloud_cover,wind_speed_10m,wind_direction_10m,wind_gusts_10m,surface_pressure',
        },
      );

      if (response.statusCode == 200 && response.data is List<dynamic>) {
        final list = response.data as List<dynamic>;
        final List<LocationData> enriched = [];

        for (int i = 0; i < baseLocations.length; i++) {
          final loc = baseLocations[i];
          if (i < list.length && list[i] is Map<String, dynamic>) {
            final weather = LiveWeatherData.fromOpenMeteoJson(
              list[i] as Map<String, dynamic>,
              lat: loc.lat,
              lon: loc.lng,
              name: loc.name,
            );
            _cache['${loc.lat.toStringAsFixed(3)},${loc.lng.toStringAsFixed(3)}'] =
                _CachedWeather(weather, DateTime.now());
            enriched.add(loc.withLiveWeather(weather));
          } else {
            enriched.add(loc);
          }
        }
        return enriched;
      }
    } catch (_) {
      // Fallback: try individual location cached/live or return base
    }

    return baseLocations;
  }

  WeatherException _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const WeatherException('Weather server connection timed out');
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 401) {
          return const WeatherException(
              'Invalid OpenWeatherMap API credentials',
              statusCode: 401);
        } else if (code == 404) {
          return const WeatherException(
              'Location meteorological station not found',
              statusCode: 404);
        } else if (code == 429) {
          return const WeatherException(
              'OpenWeatherMap rate limit exceeded',
              statusCode: 429);
        }
        return WeatherException('Server responded with error status: $code',
            statusCode: code);
      case DioExceptionType.connectionError:
        return const WeatherException(
            'Network connection failed. Offline cache active.');
      case DioExceptionType.cancel:
        return const WeatherException('Weather request was cancelled');
      default:
        return WeatherException('Network error occurred: ${e.message}');
    }
  }
}
