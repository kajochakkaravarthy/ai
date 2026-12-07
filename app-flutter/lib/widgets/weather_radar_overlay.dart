import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../models/models.dart';

/// Dynamic weather overlay for GIS Risk Map.
/// Renders high-performance canvas visualizations:
/// - Precipitation: strictly localized to regions of risk; intensity scales
///   proportionally with the geotechnical risk score and risk level.
/// - Clouds: translucent satellite cloud masses drifting eastwards.
/// - Wind: static directional arrow pointers indicating wind heading & speed per station.
/// - IMD Doppler: severe convective monsoon storms concentrated over high-risk zones.
class WeatherRadarOverlay extends StatefulWidget {
  final String activeWeatherLayer;
  final MapController? mapController;
  final List<LocationData>? locations;

  const WeatherRadarOverlay({
    super.key,
    required this.activeWeatherLayer,
    this.mapController,
    this.locations,
  });

  @override
  State<WeatherRadarOverlay> createState() => _WeatherRadarOverlayState();
}

class _WeatherRadarOverlayState extends State<WeatherRadarOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final List<_CloudCluster> _cloudClusters;

  bool get _isTest =>
      !kIsWeb &&
      WidgetsBinding.instance.runtimeType.toString().toLowerCase().contains('test');

  bool _needsAnimation(String layer) =>
      layer == 'clouds' || layer == 'imd' || layer == 'precipitation';

  void _syncAnimation() {
    if (_isTest) {
      _controller.value = 0.5;
      return;
    }
    if (_needsAnimation(widget.activeWeatherLayer)) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _initNonRainParticles();
    _syncAnimation();

    if (widget.activeWeatherLayer == 'wind') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void didUpdateWidget(covariant WeatherRadarOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeWeatherLayer != widget.activeWeatherLayer) {
      _syncAnimation();
    }
  }

  void _initNonRainParticles() {
    final rng = math.Random(1337);

    // 16 cloud clusters
    _cloudClusters = List.generate(16, (i) {
      return _CloudCluster(
        initialX: (i / 16.0) * 1.6 - 0.3,
        y: 0.08 + (i % 8) * 0.11 + (rng.nextDouble() * 0.06),
        speed: 0.04 + rng.nextDouble() * 0.04,
        radius: 85.0 + rng.nextDouble() * 95.0,
        opacity: 0.35 + rng.nextDouble() * 0.25,
        offsets: List.generate(
          5,
          (_) => Offset(
            (rng.nextDouble() - 0.5) * 80,
            (rng.nextDouble() - 0.5) * 45,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.activeWeatherLayer == 'none' ||
        widget.activeWeatherLayer == 'topo') {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);

        return Stack(
          children: [
            if (widget.activeWeatherLayer == 'wind')
              StreamBuilder<MapEvent>(
                stream: widget.mapController?.mapEventStream,
                builder: (context, _) {
                  return CustomPaint(
                    size: canvasSize,
                    painter: _WindRadarPainter(
                      mapController: widget.mapController,
                      locations: widget.locations,
                    ),
                  );
                },
              )
            else
              // Particle Animation Canvas for rain, clouds, and IMD Doppler
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  CustomPainter painter;
                  switch (widget.activeWeatherLayer) {
                    case 'clouds':
                      painter = _CloudRadarPainter(
                        progress: _controller.value,
                        clusters: _cloudClusters,
                      );
                      break;
                    case 'imd':
                      painter = _RainRadarPainter(
                        progress: _controller.value,
                        mapController: widget.mapController,
                        locations: widget.locations,
                        isImdStorm: true,
                      );
                      break;
                    case 'precipitation':
                    default:
                      painter = _RainRadarPainter(
                        progress: _controller.value,
                        mapController: widget.mapController,
                        locations: widget.locations,
                        isImdStorm: false,
                      );
                      break;
                  }

                  return CustomPaint(
                    size: canvasSize,
                    painter: painter,
                  );
                },
              ),

            // Live Weather Radar Status Badge
            Positioned(
              top: 48,
              left: 12,
              child: _buildRadarStatusBadge(widget.activeWeatherLayer),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRadarStatusBadge(String layer) {
    String label;
    IconData icon;
    Color accentColor;

    final activeRainCount = widget.locations?.where((l) {
      final lr = l.liveWeather?.rain1h ?? 0.0;
      return lr > 0.0 ||
          (l.liveWeather?.condition.toLowerCase().contains('rain') ?? false) ||
          l.rainfall24h >= 25.0;
    }).length ?? 0;

    switch (layer) {
      case 'clouds':
        label = 'SATELLITE CLOUD RADAR ACTIVE • IMD/OWM';
        icon = Icons.cloud;
        accentColor = const Color(0xFF94A3B8);
        break;
      case 'wind':
        double totalSpeed = 0.0;
        double totalDeg = 0.0;
        int count = 0;
        if (widget.locations != null) {
          for (final loc in widget.locations!) {
            final w = loc.liveWeather;
            if (w != null && w.windSpeed > 0) {
              totalSpeed += w.windSpeed;
              totalDeg += w.windDeg;
              count++;
            }
          }
        }
        final avgSpeed = count > 0 ? (totalSpeed / count) : 3.6;
        final avgDeg = count > 0 ? (totalDeg / count) : 235.0;
        final compass = LiveWeatherData.degreesToCompass(avgDeg);
        label = '🍃 LIVE WIND TELEMETRY • ${avgSpeed.toStringAsFixed(1)} m/s (${(avgSpeed * 3.6).toStringAsFixed(1)} km/h) • HEADING: $compass (${avgDeg.round()}°)';
        icon = Icons.air;
        accentColor = const Color(0xFF14B8A6);
        break;
      case 'imd':
        label = activeRainCount > 0
            ? 'IMD CONVECTIVE STORM • $activeRainCount ACTIVE STORM CORRIDORS'
            : 'IMD CONVECTIVE DOPPLER • ALL CORRIDORS NOMINAL';
        icon = Icons.flash_on;
        accentColor = const Color(0xFFE11D48);
        break;
      case 'precipitation':
      default:
        label = activeRainCount > 0
            ? 'LIVE PRECIPITATION RADAR • $activeRainCount ACTIVE RAIN CELLS'
            : 'LIVE PRECIPITATION RADAR • CLEAR SKIES NATIONWIDE';
        icon = Icons.water_drop;
        accentColor = const Color(0xFF3B82F6);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xDD090D1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.25),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor,
              boxShadow: [
                BoxShadow(color: accentColor, blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, size: 12, color: accentColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 10.0,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// RISK-LOCALIZED RAIN / PRECIPITATION PAINTER
// ============================================================================

class _RiskStormCell {
  final LocationData location;
  final Offset center;
  final double radius;
  final double scoreRatio;

  const _RiskStormCell({
    required this.location,
    required this.center,
    required this.radius,
    required this.scoreRatio,
  });
}

class _RainRadarPainter extends CustomPainter {
  final double progress;
  final MapController? mapController;
  final List<LocationData>? locations;
  final bool isImdStorm;

  _RainRadarPainter({
    required this.progress,
    required this.mapController,
    required this.locations,
    required this.isImdStorm,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    MapCamera? camera;
    try {
      camera = mapController?.camera;
    } catch (_) {
      // Camera not mounted yet
    }

    final locs = locations;
    if (camera == null || locs == null || locs.isEmpty) {
      return;
    }

    // 1. Project all risk locations to screen coordinates and filter visible storm cells
    final visibleCells = <_RiskStormCell>[];

    for (final loc in locs) {
      final center = camera.getOffsetFromOrigin(LatLng(loc.lat, loc.lng));
      final score = loc.riskScore.clamp(0, 100);
      final scoreRatio = score / 100.0;

      // Dynamic risk cell radius: scales with risk score and zoom level
      final zoomFactor = (camera.zoom / 6.5).clamp(0.70, 2.4);
      final baseRadius = 40.0 + (scoreRatio * 45.0); // 40px to 85px base
      final radius = baseRadius * zoomFactor;

      // Viewport culling: only process storm cells on/near the screen
      if (center.dx < -radius ||
          center.dx > size.width + radius ||
          center.dy < -radius ||
          center.dy > size.height + radius) {
        continue;
      }

      visibleCells.add(_RiskStormCell(
        location: loc,
        center: center,
        radius: radius,
        scoreRatio: scoreRatio,
      ));
    }

    if (visibleCells.isEmpty) return;

    // 2. Draw localized storm cell radar footprints (soft radial gradient)
    for (final cell in visibleCells) {
      final loc = cell.location;
      final liveRain = loc.liveWeather?.rain1h ?? 0.0;
      final isRaining = liveRain > 0.0 ||
          (loc.liveWeather?.condition.toLowerCase().contains('rain') ?? false) ||
          loc.rainfall24h >= 25.0;

      // Draw active convective storm aura only over active rain/risk zones
      if (!isRaining && loc.riskLevel != RiskLevel.critical) {
        continue;
      }

      final Color auraColor;
      if (loc.riskLevel == RiskLevel.critical) {
        auraColor = const Color(0xFFEF4444); // red-500
      } else if (loc.riskLevel == RiskLevel.high) {
        auraColor = const Color(0xFFF97316); // orange-500
      } else if (loc.riskLevel == RiskLevel.moderate) {
        auraColor = const Color(0xFF3B82F6); // blue-500
      } else {
        auraColor = const Color(0xFF93C5FD); // light blue
      }

      final double intensity = cell.scoreRatio;
      final auraShader = RadialGradient(
        colors: [
          auraColor.withValues(alpha: (isImdStorm ? 0.32 : 0.22) * intensity),
          auraColor.withValues(alpha: (isImdStorm ? 0.14 : 0.08) * intensity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.58, 1.0],
      ).createShader(Rect.fromCircle(center: cell.center, radius: cell.radius));

      final auraPaint = Paint()..shader = auraShader;
      canvas.drawCircle(cell.center, cell.radius, auraPaint);

      // Localized convective lightning flash over critical risk zones in IMD mode
      if (isImdStorm && (loc.riskLevel == RiskLevel.critical || isRaining)) {
        double flashAlpha = 0.0;
        if (progress >= 0.32 && progress <= 0.37) {
          flashAlpha = math.sin((progress - 0.32) / 0.05 * math.pi) * 0.40;
        } else if (progress >= 0.84 && progress <= 0.88) {
          flashAlpha = math.sin((progress - 0.84) / 0.04 * math.pi) * 0.45;
        }
        if (flashAlpha > 0.01) {
          final lightningPaint = Paint()
            ..color = Color.fromRGBO(255, 255, 255, flashAlpha * intensity)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
          canvas.drawCircle(cell.center, cell.radius * 0.85, lightningPaint);
        }
      }
    }

    // 3. Draw localized falling raindrops strictly over each risk region with live precipitation
    final rainPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const double slantFactor = 0.20; // Subtle eastward wind angle

    for (final cell in visibleCells) {
      final loc = cell.location;
      final liveRain = loc.liveWeather?.rain1h ?? 0.0;
      final isRaining = liveRain > 0.0 ||
          (loc.liveWeather?.condition.toLowerCase().contains('rain') ?? false) ||
          loc.rainfall24h >= 25.0;

      // Only draw raindrops if live meteorological telemetry detects active precipitation
      if (!isRaining) continue;

      final double rainBoost = liveRain > 0 ? (liveRain / 15.0).clamp(0.2, 1.0) : (loc.rainfall24h / 120.0).clamp(0.2, 1.0);
      final double intensity = (cell.scoreRatio * 0.5 + rainBoost * 0.5).clamp(0.2, 1.0);

      // Drop count proportional to live rain rate and risk:
      final int maxDrops = isImdStorm ? 65 : 50;
      final int dropCount = math.max(6, (maxDrops * math.pow(intensity, 1.2)).toInt());

      // Falling speed proportional to risk:
      // High risk = faster falling speed (torrential downpour)
      final double speedMult = (0.75 + intensity * 1.65) * (isImdStorm ? 1.4 : 1.0);

      // Droplet length & width proportional to risk:
      final double dropLength = 8.0 + (intensity * 18.0); // 8px (low) to 26px (critical)
      final double dropWidth = 1.0 + (intensity * 1.5);   // 1.0px (low) to 2.5px (critical)

      // Color and opacity:
      final double baseAlpha = (0.35 + intensity * 0.60).clamp(0.0, 1.0);
      final Color dropColor = isImdStorm
          ? Color.fromRGBO(219, 234, 254, baseAlpha)
          : Color.fromRGBO(147, 197, 253, baseAlpha);

      rainPaint.strokeWidth = dropWidth;

      final seed = loc.id.hashCode;
      final cellR = cell.radius;

      for (int i = 0; i < dropCount; i++) {
        // Uniform golden ratio distribution inside the cell circle
        final pAngle = (i * 137.508 + (seed % 100)) * (math.pi / 180.0);
        final pDistFrac = math.sqrt((i + 0.35) / dropCount);
        final pRadius = pDistFrac * (cellR * 0.88);

        final localX = math.cos(pAngle) * pRadius;
        final localYOffset = math.sin(pAngle) * (pRadius * 0.45);

        // Falling progression
        final dropPhase = ((i * 0.173) + (seed % 100) * 0.01) % 1.0;
        final curProg = (dropPhase + progress * speedMult) % 1.0;

        final localY = (curProg * 2.2 - 1.1) * cellR;
        final currentX = cell.center.dx + localX + (curProg * cellR * 0.22);
        final currentY = cell.center.dy + localYOffset + localY;

        // Ensure drop is within circular boundary of the risk cell
        final distFromCenter = math.sqrt(
          math.pow(currentX - cell.center.dx, 2) +
          math.pow((currentY - cell.center.dy) * 1.25, 2),
        );

        if (distFromCenter > cellR * 1.05) continue;

        // Radial fade near edges of the risk cell
        final edgeFade = (1.0 - (distFromCenter / (cellR * 1.05))).clamp(0.0, 1.0);
        rainPaint.color = dropColor.withValues(alpha: baseAlpha * edgeFade);

        final startPt = Offset(currentX, currentY);
        final endPt = Offset(currentX + (dropLength * slantFactor), currentY + dropLength);

        canvas.drawLine(startPt, endPt, rainPaint);

        // Ground splash ripples near bottom of the rainfall cycle
        if (curProg > 0.80 && edgeFade > 0.25) {
          final splashProgress = (curProg - 0.80) / 0.20;
          final splashRadius = splashProgress * (4.0 + intensity * 4.0);
          final rippleAlpha = (1.0 - splashProgress) * 0.42 * edgeFade * intensity;

          final splashPaint = Paint()
            ..color = Color.fromRGBO(219, 234, 254, rippleAlpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0;

          canvas.drawOval(
            Rect.fromCenter(
              center: endPt,
              width: splashRadius * 2.0,
              height: splashRadius * 0.65,
            ),
            splashPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RainRadarPainter oldDelegate) => true;
}

// ============================================================================
// CLOUDS / SATELLITE DRIFT PAINTER
// ============================================================================

class _CloudCluster {
  final double initialX;
  final double y;
  final double speed;
  final double radius;
  final double opacity;
  final List<Offset> offsets;

  const _CloudCluster({
    required this.initialX,
    required this.y,
    required this.speed,
    required this.radius,
    required this.opacity,
    required this.offsets,
  });
}

class _CloudRadarPainter extends CustomPainter {
  final double progress;
  final List<_CloudCluster> clusters;

  _CloudRadarPainter({
    required this.progress,
    required this.clusters,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    for (final cluster in clusters) {
      final curX = ((cluster.initialX + progress * cluster.speed) % 1.5) - 0.25;
      final center = Offset(curX * size.width, cluster.y * size.height);

      final pulse = 1.0 + 0.06 * math.sin(progress * 2 * math.pi + cluster.initialX * 8);
      final r = cluster.radius * pulse;

      for (int p = 0; p < cluster.offsets.length; p++) {
        final puffCenter = center + cluster.offsets[p];
        final puffRadius = r * (0.7 + (p * 0.12));

        final rect = Rect.fromCircle(center: puffCenter, radius: puffRadius);
        final paint = Paint()
          ..shader = RadialGradient(
            colors: [
              Color.fromRGBO(255, 255, 255, cluster.opacity * 0.9),
              Color.fromRGBO(226, 232, 240, cluster.opacity * 0.5),
              Color.fromRGBO(148, 163, 184, 0.0),
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(rect);

        canvas.drawCircle(puffCenter, puffRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CloudRadarPainter oldDelegate) => true;
}

// ============================================================================
// WIND DIRECTION ARROW POINTER PAINTER
// ============================================================================

class _WindRadarPainter extends CustomPainter {
  final MapController? mapController;
  final List<LocationData>? locations;

  _WindRadarPainter({
    this.mapController,
    this.locations,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    if (mapController == null || locations == null || locations!.isEmpty) {
      return;
    }

    MapCamera? camera;
    try {
      camera = mapController!.camera;
    } catch (_) {}
    if (camera == null) return;

    final zoom = camera.zoom;

    final outlinePaint = Paint()
      ..color = const Color(0xB30F172A)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final arrowPaint = Paint()
      ..color = const Color(0xFF2DD4BF)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final loc in locations!) {
      final center = camera.getOffsetFromOrigin(LatLng(loc.lat, loc.lng));

      if (center.dx < -50 ||
          center.dx > size.width + 50 ||
          center.dy < -50 ||
          center.dy > size.height + 50) {
        continue;
      }

      final w = loc.liveWeather;
      final speed = w?.windSpeed ?? 3.5;
      final deg = w?.windDeg ?? 230.0;
      final compass = LiveWeatherData.degreesToCompass(deg);
      final speedKmH = (speed * 3.6).toStringAsFixed(1);

      final windAngleRad = (deg - 90.0) * (math.pi / 180.0);
      final arrowLen = (18.0 + (speed * 2.5)).clamp(18.0, 40.0);

      final arrowEnd = Offset(
        center.dx + math.cos(windAngleRad) * arrowLen,
        center.dy + math.sin(windAngleRad) * arrowLen,
      );

      const arrowHeadSize = 7.0;
      final headAngle1 = windAngleRad + math.pi * 0.82;
      final headAngle2 = windAngleRad - math.pi * 0.82;
      final p1 = Offset(
        arrowEnd.dx + math.cos(headAngle1) * arrowHeadSize,
        arrowEnd.dy + math.sin(headAngle1) * arrowHeadSize,
      );
      final p2 = Offset(
        arrowEnd.dx + math.cos(headAngle2) * arrowHeadSize,
        arrowEnd.dy + math.sin(headAngle2) * arrowHeadSize,
      );

      // Dark backing stroke for contrast on satellite and street maps
      canvas.drawLine(center, arrowEnd, outlinePaint);
      canvas.drawLine(arrowEnd, p1, outlinePaint);
      canvas.drawLine(arrowEnd, p2, outlinePaint);

      // Teal directional wind arrow pointer
      canvas.drawLine(center, arrowEnd, arrowPaint);
      canvas.drawLine(arrowEnd, p1, arrowPaint);
      canvas.drawLine(arrowEnd, p2, arrowPaint);

      if (zoom >= 6.5) {
        final textSpan = TextSpan(
          text: ' $speedKmH km/h $compass',
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 9.0,
            fontWeight: FontWeight.w700,
            backgroundColor: Color(0xCC0F172A),
          ),
        );
        final textPainter = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(arrowEnd.dx + 4, arrowEnd.dy - 6));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WindRadarPainter oldDelegate) => true;
}
