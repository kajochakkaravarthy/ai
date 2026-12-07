import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';

/// Lightweight in-memory Mock HttpClientAdapter for testing Dio requests without real networks
class MockHttpAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  MockHttpAdapter(this.handler);

  factory MockHttpAdapter.json({
    required int statusCode,
    required dynamic body,
    Map<String, List<String>>? headers,
  }) {
    return MockHttpAdapter((options) async {
      final jsonBytes = utf8.encode(jsonEncode(body));
      return ResponseBody.fromBytes(
        jsonBytes,
        statusCode,
        headers: headers ?? {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}
