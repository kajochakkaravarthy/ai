import 'package:flutter/widgets.dart';

bool get isWebPlatform => false;

Future<bool> ensureGoogleMapsJsLoaded(String apiKey) async => false;

Widget buildWebInteractivePanorama({
  required double lat,
  required double lng,
  String? panoId,
  required String apiKey,
  required VoidCallback onUnavailable,
}) {
  return const SizedBox.shrink();
}
