import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_flutter/services/weather_service.dart';
import 'mock_http_adapter.dart';

void main() {
  group('WeatherService API Unit Tests', () {
    const mockApiKey = 'mock_test_key_owm';

    final mockOwmResponse = {
      'coord': {'lat': 11.55, 'lon': 76.13},
      'weather': [
        {'id': 502, 'main': 'Heavy Rain', 'description': 'heavy intensity rain', 'icon': '10d'}
      ],
      'main': {
        'temp': 21.8,
        'feels_like': 22.5,
        'humidity': 92,
        'pressure': 1009,
        'sea_level': 780,
      },
      'wind': {'speed': 5.2},
      'rain': {'1h': 18.5, '3h': 42.0},
      'clouds': {'all': 95},
      'name': 'Wayanad',
      'sys': {'country': 'IN'},
    };

    test('fetchWeatherByCoords successfully parses valid response', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: mockOwmResponse,
      );

      final service = WeatherService(dio: dio, apiKey: mockApiKey);
      final weather = await service.fetchWeatherByCoords(11.55, 76.13);

      expect(weather, isNotNull);
      expect(weather!.name, equals('Wayanad'));
      expect(weather.temp, equals(21.8));
      expect(weather.humidity, equals(92));
      expect(weather.condition, equals('Heavy Rain'));
      expect(weather.rain1h, equals(18.5));
      expect(weather.seaLevel, equals(780));
    });

    test('fetchWeatherByCity successfully encodes city query and returns data', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: mockOwmResponse,
      );

      final service = WeatherService(dio: dio, apiKey: mockApiKey);
      final weather = await service.fetchWeatherByCity('Wayanad');

      expect(weather, isNotNull);
      expect(weather!.country, equals('IN'));
    });

    test('Throws WeatherException when API key is missing', () async {
      final service = WeatherService(apiKey: '');
      expect(
        () => service.fetchWeatherByCoords(11.55, 76.13),
        throwsA(isA<WeatherException>().having((e) => e.message, 'message', contains('missing'))),
      );
    });

    test('Handles 401 Unauthorized response properly', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 401,
        body: {'cod': 401, 'message': 'Invalid API key'},
      );

      final service = WeatherService(dio: dio, apiKey: mockApiKey);
      expect(
        () => service.fetchWeatherByCoords(11.55, 76.13),
        throwsA(isA<WeatherException>().having((e) => e.statusCode, 'statusCode', equals(401))),
      );
    });

    test('Handles 404 Not Found response properly', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 404,
        body: {'cod': 404, 'message': 'city not found'},
      );

      final service = WeatherService(dio: dio, apiKey: mockApiKey);
      expect(
        () => service.fetchWeatherByCity('UnknownCity999'),
        throwsA(isA<WeatherException>().having((e) => e.statusCode, 'statusCode', equals(404))),
      );
    });

    test('Handles network connection error with graceful exception', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: 'Connection refused',
        );
      });

      final service = WeatherService(dio: dio, apiKey: mockApiKey);
      expect(
        () => service.fetchWeatherByCoords(11.55, 76.13),
        throwsA(isA<WeatherException>().having((e) => e.message, 'message', contains('Network connection failed'))),
      );
    });
  });
}
