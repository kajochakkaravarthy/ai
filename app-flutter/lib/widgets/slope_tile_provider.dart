import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import '../services/terrain_slope_service.dart';

/// Custom [TileProvider] that computes transparent raster slope tiles (°) on the
/// fly from free, CORS-enabled AWS Open Data Terrarium elevation tiles
/// (`s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png`).
///
/// Attribution: Mapzen / Tilezen / AWS Open Data (SRTM, Copernicus, et al.).
class TerrariumSlopeTileProvider extends TileProvider {
  final Dio _dio;
  final VoidCallback? onTileStart;
  final VoidCallback? onTileSuccess;
  final ValueChanged<String>? onTileError;

  TerrariumSlopeTileProvider({
    super.headers,
    Dio? dio,
    this.onTileStart,
    this.onTileSuccess,
    this.onTileError,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 10),
                responseType: ResponseType.bytes,
              ),
            );

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return _TerrariumSlopeImageProvider(
      coordinates: coordinates,
      dio: _dio,
      onTileStart: onTileStart,
      onTileSuccess: onTileSuccess,
      onTileError: onTileError,
    );
  }
}

class _TerrariumSlopeImageProvider
    extends ImageProvider<_TerrariumSlopeImageProvider> {
  final TileCoordinates coordinates;
  final Dio dio;
  final VoidCallback? onTileStart;
  final VoidCallback? onTileSuccess;
  final ValueChanged<String>? onTileError;

  const _TerrariumSlopeImageProvider({
    required this.coordinates,
    required this.dio,
    this.onTileStart,
    this.onTileSuccess,
    this.onTileError,
  });

  bool get _isWidgetTest =>
      !kIsWeb &&
      WidgetsBinding.instance.runtimeType.toString().toLowerCase().contains('test');

  @override
  Future<_TerrariumSlopeImageProvider> obtainKey(
      ImageConfiguration configuration) {
    return SynchronousFuture<_TerrariumSlopeImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _TerrariumSlopeImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(),
      scale: 1.0,
    );
  }

  Future<ui.Codec> _loadAsync() async {
    if (_isWidgetTest) {
      return _transparentTileCodec();
    }

    onTileStart?.call();
    final z = coordinates.z.clamp(0, 15);
    final x = coordinates.x;
    final y = coordinates.y;
    final url =
        'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/$z/$x/$y.png';

    try {
      final response = await dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final rawBytes = response.data;
      if (response.statusCode != 200 || rawBytes == null || rawBytes.isEmpty) {
        onTileError?.call('Slope tile unavailable (HTTP ${response.statusCode}).');
        return _transparentTileCodec();
      }

      final pngCodec = await ui.instantiateImageCodec(Uint8List.fromList(rawBytes));
      final frame = await pngCodec.getNextFrame();
      final srcImage = frame.image;
      final w = srcImage.width;
      final h = srcImage.height;
      final byteData =
          await srcImage.toByteData(format: ui.ImageByteFormat.rawRgba);
      srcImage.dispose();
      pngCodec.dispose();

      if (byteData == null || w < 3 || h < 3) {
        onTileError?.call('Unable to decode DEM tile pixels.');
        return _transparentTileCodec();
      }

      final rgba = byteData.buffer.asUint8List();
      final outRgba = _computeSlopeRgba(
        rgba: rgba,
        width: w,
        height: h,
        z: z,
        tileY: y,
      );

      final outBuffer = await ui.ImmutableBuffer.fromUint8List(outRgba);
      final descriptor = ui.ImageDescriptor.raw(
        outBuffer,
        width: w,
        height: h,
        pixelFormat: ui.PixelFormat.rgba8888,
      );
      final codec = await descriptor.instantiateCodec();
      onTileSuccess?.call();
      return codec;
    } catch (_) {
      onTileError?.call('Unable to load DEM slope tiles (offline or blocked).');
      return _transparentTileCodec();
    }
  }

  static Future<ui.Codec> _transparentTileCodec() async {
    final empty = Uint8List.fromList([0, 0, 0, 0]);
    final buf = await ui.ImmutableBuffer.fromUint8List(empty);
    final desc = ui.ImageDescriptor.raw(
      buf,
      width: 1,
      height: 1,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    return desc.instantiateCodec();
  }

  /// Converts a 256x256 Terrarium RGBA tile into a transparent geotechnical
  /// slope overlay using central finite differences.
  static Uint8List _computeSlopeRgba({
    required Uint8List rgba,
    required int width,
    required int height,
    required int z,
    required int tileY,
  }) {
    final total = width * height;
    final elev = Float64List(total);
    for (int i = 0; i < total; i++) {
      final idx = i * 4;
      elev[i] = TerrainSlopeService.decodeTerrariumElevation(
        rgba[idx],
        rgba[idx + 1],
        rgba[idx + 2],
      );
    }

    // Web Mercator ground resolution (meters per pixel) at tile center latitude & zoom z
    final n = math.pow(2.0, z).toDouble();
    final latRad = math.atan(
      _sinh(math.pi * (1.0 - 2.0 * (tileY + 0.5) / n)),
    );
    final metersPerPixel =
        ((156543.03392 * math.cos(latRad).abs()) / n).clamp(0.5, 40000.0);
    final twoDx = 2.0 * metersPerPixel;

    final out = Uint8List(total * 4);
    for (int py = 0; py < height; py++) {
      final yUp = py > 0 ? py - 1 : 0;
      final yDown = py < height - 1 ? py + 1 : height - 1;
      final dyDist = (yDown - yUp) * metersPerPixel;

      for (int px = 0; px < width; px++) {
        final xLeft = px > 0 ? px - 1 : 0;
        final xRight = px < width - 1 ? px + 1 : width - 1;
        final dxDist = (xRight - xLeft) * metersPerPixel;

        final centerElev = elev[py * width + px];
        final outIdx = (py * width + px) * 4;

        // Sea-level ocean floor / zero-or-below bathymetry stays transparent
        if (centerElev <= 0.5) {
          out[outIdx] = 0;
          out[outIdx + 1] = 0;
          out[outIdx + 2] = 0;
          out[outIdx + 3] = 0;
          continue;
        }

        final dzdx =
            (elev[py * width + xRight] - elev[py * width + xLeft]) /
                (dxDist > 0 ? dxDist : twoDx);
        final dzdy =
            (elev[yUp * width + px] - elev[yDown * width + px]) /
                (dyDist > 0 ? dyDist : twoDx);

        final slopeRad = math.atan(math.sqrt(dzdx * dzdx + dzdy * dzdy));
        final slopeDeg = (slopeRad * 180.0 / math.pi).clamp(0.0, 90.0);

        final c = TerrainSlopeService.colorForSlopeDegrees(slopeDeg);
        out[outIdx] = c.r;
        out[outIdx + 1] = c.g;
        out[outIdx + 2] = c.b;
        out[outIdx + 3] = c.a;
      }
    }
    return out;
  }

  static double _sinh(double x) => (math.exp(x) - math.exp(-x)) * 0.5;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _TerrariumSlopeImageProvider &&
        other.coordinates == coordinates;
  }

  @override
  int get hashCode => coordinates.hashCode;
}
