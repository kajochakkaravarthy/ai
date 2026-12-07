import 'package:dio/dio.dart';
import '../core/config.dart';

enum StreetViewStatus {
  available,
  unavailable,
  missingKey,
  error,
}

class StreetViewMetadata {
  final StreetViewStatus status;
  final String? panoId;
  final double? panoLat;
  final double? panoLng;
  final String? captureDate;
  final String? copyright;
  final String? message;

  const StreetViewMetadata({
    required this.status,
    this.panoId,
    this.panoLat,
    this.panoLng,
    this.captureDate,
    this.copyright,
    this.message,
  });

  bool get isAvailable => status == StreetViewStatus.available;
}

/// Client for Google Street View Metadata API (free of image quota) and
/// Street View Static API imagery URL construction.
class StreetViewService {
  final Dio _dio;
  final String _apiKey;
  final String _proxyBaseUrl;

  StreetViewService({
    Dio? dio,
    String? apiKey,
    String? proxyBaseUrl,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
              ),
            ),
        _apiKey = apiKey ?? AppConfig.googleMapsApiKey,
        _proxyBaseUrl = proxyBaseUrl ?? AppConfig.streetViewProxyBaseUrl;

  bool get hasProxy => _proxyBaseUrl.trim().isNotEmpty;
  bool get hasDirectKey => _apiKey.trim().isNotEmpty;
  bool get isConfigured => hasProxy || hasDirectKey;

  String get _cleanProxyBase {
    final trimmed = _proxyBaseUrl.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  /// Queries Google Street View Metadata API (zero image quota consumed) to
  /// verify whether an outdoor panorama exists near [lat],[lng].
  Future<StreetViewMetadata> checkAvailability(
    double lat,
    double lng, {
    int radiusMeters = 150,
  }) async {
    if (!isConfigured) {
      return const StreetViewMetadata(
        status: StreetViewStatus.missingKey,
        message:
            'Configure GOOGLE_MAPS_API_KEY or STREET_VIEW_PROXY_URL to load Street View imagery.',
      );
    }

    try {
      final Response<dynamic> response;
      if (hasProxy) {
        response = await _dio.get(
          '$_cleanProxyBase/api/streetview/metadata',
          queryParameters: {
            'lat': lat,
            'lng': lng,
            'radius': radiusMeters,
          },
        );
      } else {
        response = await _dio.get(
          'https://maps.googleapis.com/maps/api/streetview/metadata',
          queryParameters: {
            'location': '$lat,$lng',
            'radius': radiusMeters,
            'source': 'outdoor',
            'key': _apiKey,
          },
        );
      }

      if (response.data is! Map<String, dynamic>) {
        return const StreetViewMetadata(
          status: StreetViewStatus.error,
          message: 'Unexpected response from Street View metadata service.',
        );
      }

      return parseMetadataJson(
        response.data as Map<String, dynamic>,
        radiusMeters: radiusMeters,
      );
    } on DioException catch (e) {
      return StreetViewMetadata(
        status: StreetViewStatus.error,
        message: e.type == DioExceptionType.connectionError ||
                e.type == DioExceptionType.connectionTimeout
            ? 'Unable to reach Street View service (offline or blocked by CORS — use STREET_VIEW_PROXY_URL or Google Maps JS SDK on Web).'
            : 'Street View lookup failed (${e.response?.statusCode ?? 'network error'}).',
      );
    } catch (_) {
      return const StreetViewMetadata(
        status: StreetViewStatus.error,
        message: 'Unexpected error checking Street View availability.',
      );
    }
  }

  /// Parses Google Street View Metadata API JSON response cleanly.
  static StreetViewMetadata parseMetadataJson(
    Map<String, dynamic> json, {
    int radiusMeters = 150,
  }) {
    final statusStr = (json['status'] as String? ?? '').toUpperCase();
    if (statusStr == 'OK') {
      final loc = json['location'] as Map<String, dynamic>?;
      return StreetViewMetadata(
        status: StreetViewStatus.available,
        panoId: json['pano_id'] as String?,
        panoLat: (loc?['lat'] as num?)?.toDouble(),
        panoLng: (loc?['lng'] as num?)?.toDouble(),
        captureDate: json['date'] as String?,
        copyright: json['copyright'] as String?,
      );
    }

    if (statusStr == 'ZERO_RESULTS' || statusStr == 'NOT_FOUND') {
      return StreetViewMetadata(
        status: StreetViewStatus.unavailable,
        message:
            'Street View unavailable here — no outdoor panorama found within ${radiusMeters}m.',
      );
    }

    final apiErr = json['error_message'] as String?;
    return StreetViewMetadata(
      status: StreetViewStatus.error,
      message: apiErr != null && apiErr.isNotEmpty
          ? apiErr
          : 'Street View request rejected ($statusStr). Verify billing and API restrictions.',
    );
  }

  /// Builds a Street View Static API image URL (directly or via backend proxy).
  String buildStaticImageUrl({
    required double lat,
    required double lng,
    String? panoId,
    double heading = 0.0,
    double pitch = 0.0,
    int fov = 90,
    int width = 640,
    int height = 420,
  }) {
    final normalizedHeading = ((heading % 360) + 360) % 360;
    final clampedPitch = pitch.clamp(-90.0, 90.0);
    final clampedFov = fov.clamp(20, 120);
    final size = '${width.clamp(100, 640)}x${height.clamp(100, 640)}';

    if (hasProxy) {
      final params = <String, String>{
        'heading': normalizedHeading.round().toString(),
        'pitch': clampedPitch.round().toString(),
        'fov': clampedFov.toString(),
        'size': size,
      };
      if (panoId != null && panoId.isNotEmpty) {
        params['pano'] = panoId;
      } else {
        params['lat'] = lat.toStringAsFixed(6);
        params['lng'] = lng.toStringAsFixed(6);
      }
      return Uri.parse('$_cleanProxyBase/api/streetview/image')
          .replace(queryParameters: params)
          .toString();
    }

    final params = <String, String>{
      'size': size,
      'heading': normalizedHeading.round().toString(),
      'pitch': clampedPitch.round().toString(),
      'fov': clampedFov.toString(),
      'source': 'outdoor',
      'return_error_code': 'true',
      'key': _apiKey,
    };
    if (panoId != null && panoId.isNotEmpty) {
      params['pano'] = panoId;
    } else {
      params['location'] = '$lat,$lng';
    }
    return Uri.https('maps.googleapis.com', '/maps/api/streetview', params)
        .toString();
  }
}
