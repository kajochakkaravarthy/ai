import 'location_data.dart';

class SearchLocationResult {
  final String id;
  final String title;
  final String subtitle;
  final double lat;
  final double lng;
  final bool isMonitoredStation;
  final LocationData? stationData;
  final String source; // 'monitored_station', 'google_geocoder', 'osm_geocoder'

  const SearchLocationResult({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.lat,
    required this.lng,
    required this.isMonitoredStation,
    this.stationData,
    required this.source,
  });

  factory SearchLocationResult.fromNominatimJson(Map<String, dynamic> item) {
    final displayName = item['display_name'] as String? ?? '';
    final parts = displayName.split(',');
    final title = parts.isNotEmpty ? parts.first.trim() : 'Location';
    final subtitle = parts.length > 1
        ? parts.sublist(1, parts.length > 4 ? 4 : parts.length).join(',').trim()
        : 'India';

    return SearchLocationResult(
      id: 'osm-${item['place_id']}',
      title: title,
      subtitle: subtitle,
      lat: double.tryParse(item['lat']?.toString() ?? '0') ?? 0.0,
      lng: double.tryParse(item['lon']?.toString() ?? '0') ?? 0.0,
      isMonitoredStation: false,
      source: 'osm_geocoder',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'lat': lat,
        'lng': lng,
        'isMonitoredStation': isMonitoredStation,
        'source': source,
      };
}
