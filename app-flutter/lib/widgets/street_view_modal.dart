import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../core/config.dart';
import '../core/constants.dart';
import '../models/weather_data.dart';
import '../services/street_view_service.dart';
import 'street_view_panorama_stub.dart'
    if (dart.library.js_interop) 'street_view_panorama_web.dart' as sv_platform;

/// Modal panorama viewer for Google Street View at a selected station or
/// user-inspected coordinate. Preserves the map state underneath and closes
/// cleanly back to the exact map position.
class StreetViewModal extends StatefulWidget {
  final double lat;
  final double lng;
  final String title;
  final String? subtitle;
  final StreetViewService? service;

  const StreetViewModal({
    super.key,
    required this.lat,
    required this.lng,
    required this.title,
    this.subtitle,
    this.service,
  });

  static Future<void> show(
    BuildContext context, {
    required double lat,
    required double lng,
    required String title,
    String? subtitle,
    StreetViewService? service,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StreetViewModal(
        lat: lat,
        lng: lng,
        title: title,
        subtitle: subtitle,
        service: service,
      ),
    );
  }

  @override
  State<StreetViewModal> createState() => _StreetViewModalState();
}

class _StreetViewModalState extends State<StreetViewModal> {
  late final StreetViewService _service;
  bool _isLoading = true;
  bool _useInteractiveWebJs = false;
  bool _webJsMarkedUnavailable = false;
  StreetViewMetadata? _metadata;

  // Interactive camera controls for Static Street View mode
  double _heading = 0.0;
  double _pitch = 0.0;
  int _fov = 90;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? StreetViewService();
    _loadStreetView();
  }

  Future<void> _loadStreetView() async {
    setState(() {
      _isLoading = true;
      _useInteractiveWebJs = false;
      _webJsMarkedUnavailable = false;
    });

    // On Web with a direct Google Maps API key, use Google Maps JS StreetViewPanorama
    // (handles CORS natively and renders a full 360° interactive panorama).
    if (sv_platform.isWebPlatform &&
        _service.hasDirectKey &&
        !_service.hasProxy) {
      final jsReady =
          await sv_platform.ensureGoogleMapsJsLoaded(AppConfig.googleMapsApiKey);
      if (!mounted) return;
      if (jsReady) {
        setState(() {
          _useInteractiveWebJs = true;
          _isLoading = false;
        });
        return;
      }
    }

    // Cross-platform (Android, iOS, Desktop, or Proxy): check free Metadata API first
    final meta = await _service.checkAvailability(widget.lat, widget.lng);
    if (!mounted) return;
    setState(() {
      _metadata = meta;
      _isLoading = false;
    });
  }

  void _panBy(double deltaHeading, [double deltaPitch = 0.0]) {
    setState(() {
      _heading = ((_heading + deltaHeading) % 360 + 360) % 360;
      _pitch = (_pitch + deltaPitch).clamp(-60.0, 60.0);
    });
  }

  void _zoomBy(int deltaFov) {
    setState(() {
      _fov = (_fov + deltaFov).clamp(30, 110);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final modalWidth = (screenSize.width * 0.92).clamp(320.0, 880.0);
    final modalHeight = (screenSize.height * 0.84).clamp(380.0, 620.0);

    return Dialog(
      backgroundColor: AppColors.slate950,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.slate800),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: modalWidth,
        height: modalHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.slate900,
        border: Border(bottom: BorderSide(color: AppColors.slate800)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0x26F59E0B),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              LucideIcons.eye,
              size: 16,
              color: AppColors.amber400,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0x332563EB),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'STREET VIEW',
                        style: TextStyle(
                          color: AppColors.blue300,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.subtitle != null && widget.subtitle!.isNotEmpty ? '${widget.subtitle} • ' : ''}'
                  '${widget.lat.toStringAsFixed(5)}°N, ${widget.lng.toStringAsFixed(5)}°E',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.slate400,
                    fontSize: 11,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(LucideIcons.x, size: 15, color: Colors.white70),
            label: const Text(
              'Close',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.slate800,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.amber400),
            SizedBox(height: 12),
            Text(
              'Checking Google Street View coverage...',
              style: TextStyle(color: AppColors.slate300, fontSize: 12.5),
            ),
          ],
        ),
      );
    }

    if (_useInteractiveWebJs && !_webJsMarkedUnavailable) {
      return sv_platform.buildWebInteractivePanorama(
        lat: widget.lat,
        lng: widget.lng,
        apiKey: AppConfig.googleMapsApiKey,
        onUnavailable: () {
          if (mounted) {
            setState(() {
              _webJsMarkedUnavailable = true;
              _metadata = const StreetViewMetadata(
                status: StreetViewStatus.unavailable,
                message:
                    'Street View unavailable here — no outdoor panorama found within 150m.',
              );
            });
          }
        },
      );
    }

    final meta = _metadata;
    if (meta == null || meta.status == StreetViewStatus.unavailable) {
      return _buildFallbackState(
        icon: LucideIcons.map_pin_off,
        title: 'Street View unavailable here',
        subtitle: meta?.message ??
            'No outdoor Google Street View panorama is available within 150m of ${widget.lat.toStringAsFixed(4)}°N, ${widget.lng.toStringAsFixed(4)}°E.',
        isConfigNotice: false,
      );
    }

    if (meta.status == StreetViewStatus.missingKey ||
        meta.status == StreetViewStatus.error) {
      return _buildFallbackState(
        icon: meta.status == StreetViewStatus.missingKey
            ? LucideIcons.key_round
            : LucideIcons.triangle_alert,
        title: meta.status == StreetViewStatus.missingKey
            ? 'Street View API not configured'
            : 'Street View unavailable here',
        subtitle: meta.message ?? 'Unable to load Street View imagery.',
        isConfigNotice: meta.status == StreetViewStatus.missingKey,
      );
    }

    // Available via Static Street View API (Android, iOS, Desktop, or Backend Proxy)
    final imageUrl = _service.buildStaticImageUrl(
      lat: meta.panoLat ?? widget.lat,
      lng: meta.panoLng ?? widget.lng,
      panoId: meta.panoId,
      heading: _heading,
      pitch: _pitch,
      fov: _fov,
    );
    final compass = LiveWeatherData.degreesToCompass(_heading);

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onHorizontalDragEnd: (details) {
            final vx = details.primaryVelocity ?? 0;
            if (vx > 80) {
              _panBy(-35);
            } else if (vx < -80) {
              _panBy(35);
            }
          },
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: CircularProgressIndicator(color: AppColors.amber400),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return _buildFallbackState(
                icon: LucideIcons.image_off,
                title: 'Street View unavailable here',
                subtitle:
                    'Panorama image could not be loaded. Check network, API billing, or key restrictions.',
                isConfigNotice: false,
              );
            },
          ),
        ),

        // Top Metadata Attribution Overlay
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xCC020617),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: Colors.white12),
            ),
            child: Text(
              'Heading: ${_heading.round()}° ($compass) • Pitch: ${_pitch.round()}° • FOV: $_fov°'
              '${meta.captureDate != null ? ' • Captured: ${meta.captureDate}' : ''}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        // Interactive Camera Controls (Pan / Tilt / Zoom)
        Positioned(
          bottom: 14,
          left: 14,
          right: 14,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xDC020617),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _camBtn(LucideIcons.rotate_ccw, 'Pan Left', () => _panBy(-45)),
                    _camBtn(LucideIcons.rotate_cw, 'Pan Right', () => _panBy(45)),
                    _camBtn(LucideIcons.chevron_up, 'Tilt Up', () => _panBy(0, 15)),
                    _camBtn(LucideIcons.chevron_down, 'Tilt Down', () => _panBy(0, -15)),
                    _camBtn(LucideIcons.zoom_in, 'Zoom In', () => _zoomBy(-15)),
                    _camBtn(LucideIcons.zoom_out, 'Zoom Out', () => _zoomBy(15)),
                    _camBtn(
                      LucideIcons.compass,
                      'Reset View',
                      () => setState(() {
                        _heading = 0;
                        _pitch = 0;
                        _fov = 90;
                      }),
                    ),
                  ],
                ),
              ),
              if (meta.copyright != null && meta.copyright!.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xCC020617),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    meta.copyright!,
                    style: const TextStyle(
                      color: AppColors.slate300,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _camBtn(IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 15, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildFallbackState({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isConfigNotice,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.slate900,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.slate700),
                ),
                child: Icon(icon, size: 28, color: AppColors.amber400),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.slate400,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              if (isConfigNotice) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.slate900,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: AppColors.slate800),
                  ),
                  child: const Text(
                    'Pass --dart-define=GOOGLE_MAPS_API_KEY=... or --dart-define=STREET_VIEW_PROXY_URL=http://localhost:8787 (with server/proxy.mjs).',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.blue300,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _loadStreetView,
                    icon: const Icon(LucideIcons.refresh_cw, size: 14),
                    label: const Text('Retry'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.slate200,
                      side: const BorderSide(color: AppColors.slate700),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.nerBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Return to Map'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
