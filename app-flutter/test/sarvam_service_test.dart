import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_flutter/services/sarvam_service.dart';
import 'mock_http_adapter.dart';

void main() {
  group('SarvamService API Unit Tests', () {
    const mockApiKey = 'mock_test_key_sarvam';

    test('translate successfully returns translated text for Hindi', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: {'translated_text': 'भूस्खलन की पूर्व चेतावनी'},
      );

      final service = SarvamService(dio: dio, apiKey: mockApiKey);
      final result = await service.translate(
        text: 'Landslide Early Warning',
        targetLangCode: 'hi',
      );

      expect(result, equals('भूस्खलन की पूर्व चेतावनी'));
    });

    test('translate returns original text immediately when target language is English', () async {
      final dio = Dio();
      final service = SarvamService(dio: dio, apiKey: mockApiKey);
      final result = await service.translate(
        text: 'Landslide Early Warning',
        targetLangCode: 'en',
      );

      expect(result, equals('Landslide Early Warning'));
    });

    test('synthesizeSpeech returns base64 audio URI string on 200 success', () async {
      const mockBase64 = 'UklGRiQAAABXQVZFZm10IBAAAAABAAEA...';
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: {
          'audios': [mockBase64],
        },
      );

      final service = SarvamService(dio: dio, apiKey: mockApiKey);
      final audioResult = await service.synthesizeSpeech(
        text: 'Warning alert in Wayanad',
        langCode: 'ml',
      );

      expect(audioResult, equals(mockBase64));
    });

    test('Handles 401 Unauthorized for invalid subscription key', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 401,
        body: {'message': 'Invalid subscription key'},
      );

      final service = SarvamService(dio: dio, apiKey: mockApiKey);
      expect(
        () => service.translate(text: 'Warning', targetLangCode: 'hi'),
        throwsA(isA<SarvamException>().having((e) => e.statusCode, 'statusCode', equals(401))),
      );
    });

    test('Handles timeout gracefully with SarvamException', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        );
      });

      final service = SarvamService(dio: dio, apiKey: mockApiKey);
      expect(
        () => service.translate(text: 'Warning', targetLangCode: 'hi'),
        throwsA(isA<SarvamException>().having((e) => e.message, 'message', contains('timed out'))),
      );
    });
  });
}
