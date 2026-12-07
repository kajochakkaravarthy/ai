import 'dart:math' as math;
import 'package:dio/dio.dart';

enum TerrainSlopeStatus {
  available,
  unavailable,
}

/// Terrain-derived slope measurement for a specific coordinate.
/// Explicitly distinguishes unavailable/offline data (`slopeDegrees == null`)
/// from an actual flat terrain reading (`slopeDegrees == 0.0`).
class TerrainSlopeResult {
  final double? slopeDegrees;
  final double? elevationMeters;
  final TerrainSlopeStatus status;
  final String source;
  final String? errorMessage;

  const TerrainSlopeResult({
    required this.slopeDegrees,
    required this.elevationMeters,
    required this.status,
    required this.source,
    this.errorMessage,
  });

  const TerrainSlopeResult.unavailable([String? message])
      : slopeDegrees = null,
        elevationMeters = null,
        status = TerrainSlopeStatus.unavailable,
        source = 'Unavailable',
        errorMessage = message;

  bool get isAvailable =>
      status == TerrainSlopeStatus.available && slopeDegrees != null;
}

class _CachedTerrainSlope {
  final TerrainSlopeResult result;
  final DateTime timestamp;

  const _CachedTerrainSlope(this.result, this.timestamp);

  bool get isExpired => DateTime.now().difference(timestamp).inMinutes > 30;
}

/// Derives real topographic slope angles and elevation from DEM data
/// (Open-Meteo Copernicus DEM API) and provides Terrarium DEM slope math
/// for client-side transparent slope tile rendering.
class TerrainSlopeService {
  final Dio _dio;
  final bool _isCustomDio;

  static final Map<String, _CachedTerrainSlope> _cache = {};

  TerrainSlopeService({Dio? dio})
      : _isCustomDio = dio != null,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.open-meteo.com/v1',
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
              ),
            );

  /// Fetches a 5-point elevation stencil around [lat],[lng] and computes
  /// terrain slope angle in degrees using central finite differences.
  /// Never fabricates a fallback slope when offline or outside coverage.
  Future<TerrainSlopeResult> fetchTerrainSlope(double lat, double lng) async {
    if (!lat.isFinite ||
        !lng.isFinite ||
        lat < -85.0 ||
        lat > 85.0 ||
        lng < -180.0 ||
        lng > 180.0) {
      return const TerrainSlopeResult.unavailable(
        'Coordinates outside terrain DEM coverage.',
      );
    }

    final cacheKey = '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';
    if (!_isCustomDio) {
      final cached = _cache[cacheKey];
      if (cached != null && !cached.isExpired) {
        return cached.result;
      }
    }

    const double deltaLat = 0.0008; // ~89m sampling step
    final cosLat = math.cos(lat * math.pi / 180.0).abs().clamp(0.1, 1.0);
    final deltaLng = deltaLat / cosLat;

    final lats = [
      lat,
      (lat + deltaLat).clamp(-85.0, 85.0),
      (lat - deltaLat).clamp(-85.0, 85.0),
      lat,
      lat,
    ];
    final lngs = [
      lng,
      lng,
      lng,
      lng + deltaLng,
      lng - deltaLng,
    ];

    try {
      final response = await _dio.get(
        '/elevation',
        queryParameters: {
          'latitude': lats.map((v) => v.toStringAsFixed(6)).join(','),
          'longitude': lngs.map((v) => v.toStringAsFixed(6)).join(','),
        },
      );

      if (response.statusCode != 200 || response.data is! Map<String, dynamic>) {
        return TerrainSlopeResult.unavailable(
          'Terrain elevation service returned HTTP ${response.statusCode}.',
        );
      }

      final data = response.data as Map<String, dynamic>;
      final rawList = data['elevation'];
      if (rawList is! List || rawList.length < 5) {
        return const TerrainSlopeResult.unavailable(
          'Terrain elevation sample incomplete.',
        );
      }

      final values = <double>[];
      for (int i = 0; i < 5; i++) {
        final item = rawList[i];
        if (item is! num || !item.toDouble().isFinite) {
          return const TerrainSlopeResult.unavailable(
            'Point outside DEM elevation coverage.',
          );
        }
        values.add(item.toDouble());
      }

      final centerElev = values[0];
      final northElev = values[1];
      final southElev = values[2];
      final eastElev = values[3];
      final westElev = values[4];

      final dyMeters = (lats[1] - lats[2]).abs() * 111320.0;
      final dxMeters = 2.0 * deltaLng * 111320.0 * cosLat;
      final slope = computeSlopeDegreesFromStencil(
        northMeters: northElev,
        southMeters: southElev,
        eastMeters: eastElev,
        westMeters: westElev,
        dxMeters: dxMeters,
        dyMeters: dyMeters,
      );

      if (slope == null) {
        return const TerrainSlopeResult.unavailable(
          'Unable to compute valid terrain slope.',
        );
      }

      final result = TerrainSlopeResult(
        slopeDegrees: slope,
        elevationMeters: (centerElev * 10.0).roundToDouble() / 10.0,
        status: TerrainSlopeStatus.available,
        source: 'Copernicus DEM (Open-Meteo)',
      );

      if (!_isCustomDio) {
        _cache[cacheKey] = _CachedTerrainSlope(result, DateTime.now());
      }
      return result;
    } on DioException catch (e) {
      return TerrainSlopeResult.unavailable(
        e.type == DioExceptionType.connectionError ||
                e.type == DioExceptionType.connectionTimeout
            ? 'Terrain slope service offline.'
            : 'Terrain slope lookup failed (${e.response?.statusCode ?? 'network'}).',
      );
    } catch (_) {
      return const TerrainSlopeResult.unavailable(
        'Terrain slope unavailable.',
      );
    }
  }

  /// Computes slope in degrees [0.0, 90.0] from N/S/E/W elevation samples.
  static double? computeSlopeDegreesFromStencil({
    required double northMeters,
    required double southMeters,
    required double eastMeters,
    required double westMeters,
    required double dxMeters,
    required double dyMeters,
  }) {
    if (dxMeters <= 0 ||
        dyMeters <= 0 ||
        !northMeters.isFinite ||
        !southMeters.isFinite ||
        !eastMeters.isFinite ||
        !westMeters.isFinite) {
      return null;
    }

    final dzdx = (eastMeters - westMeters) / dxMeters;
    final dzdy = (northMeters - southMeters) / dyMeters;
    final slopeRad = math.atan(math.sqrt(dzdx * dzdx + dzdy * dzdy));
    final deg = (slopeRad * 180.0 / math.pi).clamp(0.0, 90.0);
    return (deg * 10.0).roundToDouble() / 10.0;
  }

  /// Decodes AWS Open Data Terrarium RGB elevation in meters:
  /// `(R * 256 + G + B / 256) - 32768`
  static double decodeTerrariumElevation(int r, int g, int b) {
    return (r * 256.0 + g + b / 256.0) - 32768.0;
  }

  /// Geotechnical transparent RGBA color ramp for public DEM slope tiles.
  /// Matches the UI slope legend in degrees (°):
  /// - 0°–10°: light emerald (low alpha so basemap stays sharp)
  /// - 10°–20°: lime / yellow-green
  /// - 20°–30°: amber
  /// - 30°–45°: orange-red
  /// - >45°: deep crimson
  static ({int r, int g, int b, int a}) colorForSlopeDegrees(double deg) {
    final s = deg.clamp(0.0, 90.0);
    if (s < 5.0) {
      return (r: 34, g: 197, b: 94, a: 28); // near-transparent gentle valley
    } else if (s < 10.0) {
      return (r: 34, g: 197, b: 94, a: 75); // emerald-500
    } else if (s < 20.0) {
      return (r: 132, g: 204, b: 22, a: 135); // lime-500
    } else if (s < 30.0) {
      return (r: 245, g: 158, b: 11, a: 175); // amber-500
    } else if (s < 45.0) {
      return (r: 239, g: 68, b: 68, a: 205); // red-500
    } else {
      return (r: 153, g: 27, b: 27, a: 230); // red-800 extreme scarp
    }
  }
}
