import 'dart:math' as math;
import 'package:dio/dio.dart';
import '../models/models.dart';
import 'mock_data.dart';

/// Exception thrown on location search errors.
class LocationSearchException implements Exception {
  final String message;
  const LocationSearchException(this.message);

  @override
  String toString() => 'LocationSearchException: $message';
}

/// Service combining local monitored risk stations with OpenStreetMap Nominatim geocoding.
class LocationSearchService {
  final Dio _dio;
  final List<LocationData> _monitoredStations;

  LocationSearchService({
    Dio? dio,
    List<LocationData>? stations,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://nominatim.openstreetmap.org',
                connectTimeout: const Duration(seconds: 6),
                receiveTimeout: const Duration(seconds: 6),
                headers: {
                  'User-Agent': 'BharatLensLandslideMonitor/1.0',
                  'Accept-Language': 'en',
                },
              ),
            ),
        _monitoredStations = stations ?? MockData.riskLocations;

  /// Fast instant local station filter
  List<SearchLocationResult> searchMonitoredStations(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];

    return _monitoredStations.where((loc) {
      final name = loc.name.toLowerCase();
      final state = loc.state.toLowerCase();
      final reg = loc.region.label.toLowerCase();
      final corridor = loc.criticalCorridor?.toLowerCase() ?? '';

      final isOoty = (q.contains('ooty') || q.contains('udhaga')) && name.contains('nilgiri');
      final isCoonoor = q.contains('coonoor') && name.contains('nilgiri');

      return name.contains(q) ||
          state.contains(q) ||
          reg.contains(q) ||
          corridor.contains(q) ||
          isOoty ||
          isCoonoor;
    }).map((loc) {
      return SearchLocationResult(
        id: loc.id,
        title: loc.name,
        subtitle: '${loc.state} • ${loc.region.label} • ${loc.riskLevel.label} (${loc.riskScore}%)',
        lat: loc.lat,
        lng: loc.lng,
        isMonitoredStation: true,
        stationData: loc,
        source: 'monitored_station',
      );
    }).toList();
  }

  /// Nominatim geocoder query across India
  Future<List<SearchLocationResult>> searchNominatim(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return [];

    try {
      final response = await _dio.get(
        '/search',
        queryParameters: {
          'format': 'json',
          'countrycodes': 'in',
          'limit': 4,
          'q': clean,
        },
      );

      if (response.statusCode == 200 && response.data is List<dynamic>) {
        final list = response.data as List<dynamic>;
        return list
            .whereType<Map<String, dynamic>>()
            .map((item) => SearchLocationResult.fromNominatimJson(item))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw LocationSearchException('Nominatim network error: ${e.message}');
    } catch (e) {
      return [];
    }
  }

  /// Unified search: Station matches + Nominatim external results
  Future<List<SearchLocationResult>> searchAll(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return [];

    final stationResults = searchMonitoredStations(clean);
    if (clean.length < 3) {
      return stationResults;
    }

    List<SearchLocationResult> externalResults = [];
    try {
      externalResults = await searchNominatim(clean);
    } catch (_) {
      externalResults = [];
    }

    // Deduplicate external results that are within 0.08 degrees (~9 km) of station
    final filteredExternal = externalResults.where((ext) {
      return !stationResults.any((st) {
        final dLat = (st.lat - ext.lat).abs();
        final dLng = (st.lng - ext.lng).abs();
        return dLat < 0.08 && dLng < 0.08;
      });
    }).toList();

    final combined = [...stationResults, ...filteredExternal];
    return combined.sublist(0, math.min(8, combined.length));
  }
}
