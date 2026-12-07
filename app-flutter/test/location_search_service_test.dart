import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_flutter/services/location_search_service.dart';
import 'mock_http_adapter.dart';

void main() {
  group('LocationSearchService Unit Tests', () {
    test('searchMonitoredStations finds matching stations by name', () {
      final service = LocationSearchService();
      final results = service.searchMonitoredStations('Wayanad');

      expect(results.isNotEmpty, isTrue);
      expect(results.first.title, contains('Wayanad'));
      expect(results.first.isMonitoredStation, isTrue);
    });

    test('searchMonitoredStations handles aliases like ooty -> Nilgiris', () {
      final service = LocationSearchService();
      final results = service.searchMonitoredStations('ooty');

      expect(results.isNotEmpty, isTrue);
      expect(results.first.title, contains('Nilgiris'));
    });

    test('searchNominatim correctly parses OSM geocoder response', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: [
          {
            'place_id': 123456,
            'lat': '11.9312',
            'lon': '76.9214',
            'display_name': 'Mananthavady, Wayanad, Kerala, India',
          }
        ],
      );

      final service = LocationSearchService(dio: dio);
      final results = await service.searchNominatim('Mananthavady');

      expect(results.length, equals(1));
      expect(results.first.title, equals('Mananthavady'));
      expect(results.first.lat, equals(11.9312));
      expect(results.first.lng, equals(76.9214));
      expect(results.first.isMonitoredStation, isFalse);
    });

    test('searchAll combines station results and external results', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: [
          {
            'place_id': 999999,
            'lat': '28.6139',
            'lon': '77.2090',
            'display_name': 'New Delhi, Delhi, India',
          }
        ],
      );

      final service = LocationSearchService(dio: dio);
      final results = await service.searchAll('New Delhi');

      expect(results.any((r) => r.title.contains('New Delhi')), isTrue);
    });
  });
}
