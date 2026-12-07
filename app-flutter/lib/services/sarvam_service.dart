import 'package:dio/dio.dart';
import '../core/config.dart';

/// Exception thrown by Sarvam AI translation or TTS requests.
class SarvamException implements Exception {
  final String message;
  final int? statusCode;

  const SarvamException(this.message, {this.statusCode});

  @override
  String toString() => 'SarvamException: $message (status: $statusCode)';
}

/// Metadata for supported Indian languages.
class SarvamLanguage {
  final String code;
  final String sarvamCode;
  final String name;
  final String nativeName;
  final String region;

  const SarvamLanguage({
    required this.code,
    required this.sarvamCode,
    required this.name,
    required this.nativeName,
    required this.region,
  });
}

/// Service client for Sarvam AI Mayura Translation & Bulbul Speech API.
class SarvamService {
  final Dio _dio;
  final String _apiKey;

  static const List<SarvamLanguage> supportedLanguages = [
    SarvamLanguage(code: 'en', sarvamCode: 'en-IN', name: 'English', nativeName: 'English', region: 'Pan-India'),
    SarvamLanguage(code: 'hi', sarvamCode: 'hi-IN', name: 'Hindi', nativeName: 'हिन्दी', region: 'North / Central India'),
    SarvamLanguage(code: 'ml', sarvamCode: 'ml-IN', name: 'Malayalam', nativeName: 'മലയാളം', region: 'Kerala & Western Ghats'),
    SarvamLanguage(code: 'ta', sarvamCode: 'ta-IN', name: 'Tamil', nativeName: 'தமிழ்', region: 'Tamil Nadu & Nilgiris'),
    SarvamLanguage(code: 'te', sarvamCode: 'te-IN', name: 'Telugu', nativeName: 'తెలుగు', region: 'Andhra Pradesh & Eastern Ghats'),
    SarvamLanguage(code: 'mr', sarvamCode: 'mr-IN', name: 'Marathi', nativeName: 'मराठी', region: 'Maharashtra & Western Ghats'),
    SarvamLanguage(code: 'bn', sarvamCode: 'bn-IN', name: 'Bengali', nativeName: 'বাংলা', region: 'West Bengal & North-East'),
    SarvamLanguage(code: 'kn', sarvamCode: 'kn-IN', name: 'Kannada', nativeName: 'ಕನ್ನಡ', region: 'Karnataka & Western Ghats'),
    SarvamLanguage(code: 'gu', sarvamCode: 'gu-IN', name: 'Gujarati', nativeName: 'ગુજરાતી', region: 'Gujarat & Western Coast'),
    SarvamLanguage(code: 'pa', sarvamCode: 'pa-IN', name: 'Punjabi', nativeName: 'ਪੰਜਾਬੀ', region: 'Punjab & Western Himalayas'),
    SarvamLanguage(code: 'or', sarvamCode: 'od-IN', name: 'Odia', nativeName: 'ଓଡ଼ିଆ', region: 'Odisha & Eastern Ghats'),
  ];

  static final Map<String, SarvamLanguage> languageMap = {
    for (var l in supportedLanguages) l.code: l,
  };

  SarvamService({
    Dio? dio,
    String? apiKey,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.sarvam.ai',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            ),
        _apiKey = apiKey ?? AppConfig.sarvamApiKey;

  /// Translates input text into target Indian language using Sarvam Mayura:v1.
  Future<String> translate({
    required String text,
    required String targetLangCode,
    String sourceLangCode = 'en-IN',
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return text;
    if (targetLangCode == 'en') return text;

    final targetInfo = languageMap[targetLangCode];
    if (targetInfo == null) return text;

    if (_apiKey.isEmpty) {
      throw const SarvamException('Sarvam AI API subscription key is not configured');
    }

    try {
      final response = await _dio.post(
        '/translate',
        options: Options(
          headers: {
            'api-subscription-key': _apiKey,
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'input': clean,
          'source_language_code': sourceLangCode,
          'target_language_code': targetInfo.sarvamCode,
          'model': 'mayura:v1',
        },
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final translated = data['translated_text'] as String?;
        if (translated != null && translated.isNotEmpty) {
          return translated;
        }
      }
      return text;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      if (e is SarvamException) rethrow;
      throw SarvamException('Translation request failed: $e');
    }
  }

  /// Synthesizes natural human Indic speech using Sarvam Bulbul:v3 TTS.
  /// Returns base64-encoded WAV string.
  Future<String?> synthesizeSpeech({
    required String text,
    required String langCode,
    String speaker = 'aditya',
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return null;

    final targetInfo = languageMap[langCode] ?? languageMap['hi']!;

    if (_apiKey.isEmpty) {
      throw const SarvamException('Sarvam AI API subscription key is not configured');
    }

    try {
      final response = await _dio.post(
        '/text-to-speech',
        options: Options(
          headers: {
            'api-subscription-key': _apiKey,
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'text': clean.length > 450 ? clean.substring(0, 450) : clean,
          'language_code': targetInfo.sarvamCode,
          'speaker': speaker,
          'model': 'bulbul:v3',
        },
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final audios = data['audios'] as List<dynamic>?;
        if (audios != null && audios.isNotEmpty) {
          return audios.first.toString();
        }
      }
      return null;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      if (e is SarvamException) rethrow;
      throw SarvamException('Speech synthesis failed: $e');
    }
  }

  SarvamException _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const SarvamException('Sarvam AI service timed out');
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 401 || code == 403) {
          return const SarvamException('Invalid Sarvam subscription key', statusCode: 401);
        } else if (code == 429) {
          return const SarvamException('Sarvam AI quota or rate limit exceeded', statusCode: 429);
        }
        return SarvamException('Sarvam API returned error status: $code', statusCode: code);
      case DioExceptionType.connectionError:
        return const SarvamException('Network failure communicating with Sarvam AI');
      default:
        return SarvamException('Sarvam request error: ${e.message}');
    }
  }
}
