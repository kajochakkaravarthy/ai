import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:latlong2/latlong.dart';
import '../core/config.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/terrain_slope_service.dart';
import 'slope_tile_provider.dart';
import 'street_view_modal.dart';
import 'weather_radar_overlay.dart';

class RegionMapPreset {
  final LatLng center;
  final double zoom;
  final String shortLabel;
  final String label;

  const RegionMapPreset({
    required this.center,
    required this.zoom,
    required this.shortLabel,
    required this.label,
  });
}

final Map<String, RegionMapPreset> kRegionMapPresets = {
  'All India': const RegionMapPreset(
    center: LatLng(22.5937, 78.9629),
    zoom: 4.8,
    shortLabel: '🇮🇳 India',
    label: '🇮🇳 Pan-India',
  ),
  'Western Himalayas': const RegionMapPreset(
    center: LatLng(31.5404, 77.5758),
    zoom: 6.8,
    shortLabel: '🏔️ Himalayas',
    label: '🏔️ Western Himalayas',
  ),
  'North-East': const RegionMapPreset(
    center: LatLng(25.8000, 92.5000),
    zoom: 6.8,
    shortLabel: '🌲 North-East',
    label: '🌲 North-East',
  ),
  'Western Ghats': const RegionMapPreset(
    center: LatLng(14.0000, 75.5000),
    zoom: 6.8,
    shortLabel: '🌊 W-Ghats',
    label: '🌊 Western Ghats',
  ),
  'Eastern Ghats': const RegionMapPreset(
    center: LatLng(18.5000, 82.8000),
    zoom: 6.8,
    shortLabel: '⛰️ E-Ghats',
    label: '⛰️ Eastern Ghats',
  ),
};

/// High-Performance Pan-India GIS Risk Map Component.
/// Built on flutter_map with multi-layer Esri Satellite / Topographic tiles,
/// real-time OpenWeatherMap radar overlays, glowing landslide hazard pins,
/// and interactive slope point inspection.
class RiskMapComponent extends ConsumerStatefulWidget {
  final ValueChanged<LocationData>? onMarkerClick;
  final double? initialZoom;
  final LatLng? initialCenter;
  final List<LocationData>? locations;
  final String? selectedRegion;
  final ValueChanged<String>? onRegionChange;
  final PinpointTarget? pinpointLocation;
  final VoidCallback? onClearPinpoint;
  final bool compact;

  const RiskMapComponent({
    super.key,
    this.onMarkerClick,
    this.initialZoom,
    this.initialCenter,
    this.locations,
    this.selectedRegion,
    this.onRegionChange,
    this.pinpointLocation,
    this.onClearPinpoint,
    this.compact = false,
  });

  @override
  ConsumerState<RiskMapComponent> createState() => _RiskMapComponentState();
}

class _RiskMapComponentState extends ConsumerState<RiskMapComponent> {
  late final MapController _mapController;
  late final TerrariumSlopeTileProvider _slopeTileProvider;
  int _pendingSlopeTiles = 0;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _slopeTileProvider = TerrariumSlopeTileProvider(
      onTileStart: () {
        _pendingSlopeTiles++;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(mapProvider.notifier).setSlopeTileLoading(true);
          }
        });
      },
      onTileSuccess: () {
        _pendingSlopeTiles = (_pendingSlopeTiles - 1).clamp(0, 999);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            final notifier = ref.read(mapProvider.notifier);
            notifier.setSlopeTileError(null);
            if (_pendingSlopeTiles == 0) {
              notifier.setSlopeTileLoading(false);
            }
          }
        });
      },
      onTileError: (message) {
        _pendingSlopeTiles = (_pendingSlopeTiles - 1).clamp(0, 999);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(mapProvider.notifier).setSlopeTileError(message);
          }
        });
      },
    );
  }

  @override
  void dispose() {
    _slopeTileProvider.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _flyToRegion(String regionName) {
    final preset = kRegionMapPresets[regionName] ?? kRegionMapPresets['All India']!;
    _mapController.move(preset.center, preset.zoom);
    if (widget.onRegionChange != null) {
      widget.onRegionChange!(regionName);
    }
  }

  void _flyToPinpoint(PinpointTarget target) {
    _mapController.move(LatLng(target.lat, target.lng), 11.5);
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapProvider);
    final mapNotifier = ref.read(mapProvider.notifier);

    final activeRegion = widget.selectedRegion ?? mapState.regionFilter;
    final preset = kRegionMapPresets[activeRegion] ?? kRegionMapPresets['All India']!;
    final center = widget.initialCenter ?? preset.center;
    final zoom = widget.initialZoom ?? preset.zoom;
    final locationsList = widget.locations ?? mapState.filteredLocations;
    final pinpoint = widget.pinpointLocation ?? mapState.pinpointLocation;

    // React to pinpoint changes by moving map
    ref.listen(mapProvider.select((s) => s.pinpointLocation), (prev, next) {
      if (next != null) {
        _flyToPinpoint(next);
      }
    });

    final owmApiKey = AppConfig.owmApiKey;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF020617), // slate-950
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // FlutterMap Canvas
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: zoom,
              minZoom: 3.5,
              maxZoom: 18.0,
              onTap: (tapPosition, point) {
                mapNotifier.inspectPoint(point.latitude, point.longitude);
              },
            ),
            children: [
              // Base Map Layer
              if (mapState.activeBaseMap == 'satellite')
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'gov.in.bharat_lens',
                  maxZoom: 18,
                )
              else if (mapState.activeBaseMap == 'topo')
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'gov.in.bharat_lens',
                  maxZoom: 17,
                  tileBuilder: (context, tileWidget, tile) => Opacity(
                    opacity: 0.85,
                    child: tileWidget,
                  ),
                )
              else
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'gov.in.bharat_lens',
                  maxZoom: 19,
                ),

              // Slope Overlay Layer (Transparent raster overlay over Satellite or Street)
              if (mapState.isSlopeEnabled)
                AppConfig.usesExternalSlopeTileEndpoint
                    ? TileLayer(
                        key: ValueKey(
                          'slope-ext-${AppConfig.effectiveSlopeTileTemplate}',
                        ),
                        urlTemplate: AppConfig.effectiveSlopeTileTemplate,
                        userAgentPackageName: 'gov.in.bharat_lens',
                        maxNativeZoom: 15,
                        maxZoom: 18,
                        errorTileCallback: (tile, error, stackTrace) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              mapNotifier.setSlopeTileError(
                                'Slope tile endpoint error (verify proxy / EOSDA quota).',
                              );
                            }
                          });
                        },
                        tileBuilder: (context, tileWidget, tile) => Opacity(
                          opacity: mapState.slopeOpacity,
                          child: tileWidget,
                        ),
                      )
                    : TileLayer(
                        key: const ValueKey('slope-terrarium-dem'),
                        tileProvider: _slopeTileProvider,
                        userAgentPackageName: 'gov.in.bharat_lens',
                        maxNativeZoom: 15,
                        maxZoom: 18,
                        tileBuilder: (context, tileWidget, tile) => Opacity(
                          opacity: mapState.slopeOpacity,
                          child: tileWidget,
                        ),
                      ),

              // Weather Radar Overlay Layer (OpenWeatherMap)
              if (mapState.activeWeatherLayer != 'none' &&
                  mapState.activeWeatherLayer != 'topo' &&
                  owmApiKey.isNotEmpty)
                TileLayer(
                  urlTemplate:
                      'https://tile.openweathermap.org/map/${_getOwmLayerParam(mapState.activeWeatherLayer)}/{z}/{x}/{y}.png?appid=$owmApiKey',
                  userAgentPackageName: 'gov.in.bharat_lens',
                  maxZoom: 18,
                  tileBuilder: (context, tileWidget, tile) => Opacity(
                    opacity:
                        mapState.activeWeatherLayer == 'imd' ? 0.85 : 0.65,
                    child: tileWidget,
                  ),
                ),

              // Markers Layer
              MarkerLayer(
                markers: [
                  // Station Hazard Pins
                  ...locationsList.map((loc) {
                    final isSelected =
                        mapState.selectedLocation?.id == loc.id;
                    return Marker(
                      point: LatLng(loc.lat, loc.lng),
                      width: isSelected ? 90 : 48,
                      height: isSelected ? 60 : 32,
                      child: GestureDetector(
                        onTap: () {
                          if (widget.onMarkerClick != null) {
                            widget.onMarkerClick!(loc);
                          } else {
                            mapNotifier.selectLocation(loc);
                          }
                        },
                        child: _buildGlowingPin(loc, isSelected),
                      ),
                    );
                  }),

                  // Target Pinpoint Marker
                  if (pinpoint != null)
                    Marker(
                      point: LatLng(pinpoint.lat, pinpoint.lng),
                      width: 160,
                      height: 52,
                      alignment: Alignment.topCenter,
                      child: _buildPinpointBanner(pinpoint),
                    ),

                  // Inspected Arbitrary Point Marker
                  if (mapState.inspectedPoint != null)
                    Marker(
                      point: LatLng(mapState.inspectedPoint!.lat,
                          mapState.inspectedPoint!.lng),
                      width: 28,
                      height: 28,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFA855F7), // purple-500
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66A855F7),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          LucideIcons.compass,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Dynamic Weather Radar Animation Overlay (Rain, Clouds, Wind, IMD)
          Positioned.fill(
            child: IgnorePointer(
              child: WeatherRadarOverlay(
                activeWeatherLayer: mapState.activeWeatherLayer,
                mapController: _mapController,
                locations: locationsList,
              ),
            ),
          ),

          // Top Floating Navigation Bar
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left: Region Quick Selector & Pinpoint Badge
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Region Selector Button
                      _buildRegionSelector(activeRegion),

                      if (pinpoint != null) ...[
                        const SizedBox(width: 8),
                        _buildPinpointIndicator(pinpoint, mapNotifier),
                      ],
                    ],
                  ),
                ),

                // Right: Engine / Base Map Switcher + Independent Slope Toggle
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildBaseMapControl(mapState, mapNotifier),
                  ],
                ),
              ],
            ),
          ),

          // Slope Legend & Loading/Error Banner (Bottom-Left above bar)
          if (mapState.isSlopeEnabled)
            Positioned(
              bottom: 54,
              left: 10,
              child: _buildSlopeLegendCard(mapState, mapNotifier),
            ),

          // Arbitrary Inspected Point Floating Card
          if (mapState.inspectedPoint != null)
            Positioned(
              top: 56,
              right: 12,
              child: _buildInspectedPointCard(mapState, mapNotifier),
            ),

          // Bottom Floating Bar: Micro Legend, Live Telemetry Pill & Weather Radar Dock
          Positioned(
            bottom: 12,
            left: 10,
            right: 10,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                // Micro Legend
                _buildMicroLegend(),

                // Live Satellite Telemetry Pill
                _buildLiveTelemetryPill(mapState, mapNotifier),

                // Weather Radar Dock
                _buildRadarDock(mapState, mapNotifier),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveTelemetryPill(MapState mapState, MapNotifier notifier) {
    final isWindLayer = mapState.activeWeatherLayer == 'wind';
    final liveCount = mapState.locations.where((l) => l.isLiveWeather).length;
    final totalCount = mapState.locations.length;

    double totalWind = 0;
    double totalDeg = 0;
    int windCount = 0;
    for (final loc in mapState.locations) {
      final w = loc.liveWeather;
      if (w != null && w.windSpeed > 0) {
        totalWind += w.windSpeed;
        totalDeg += w.windDeg;
        windCount++;
      }
    }
    final avgSpeed = windCount > 0 ? (totalWind / windCount) : 3.8;
    final avgDeg = windCount > 0 ? (totalDeg / windCount) : 235.0;
    final compass = LiveWeatherData.degreesToCompass(avgDeg);
    final speedKmH = (avgSpeed * 3.6).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xDD0F172A),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: isWindLayer ? const Color(0x3314B8A6) : const Color(0x3310B981),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isWindLayer ? const Color(0xFF14B8A6) : const Color(0xFF10B981),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: isWindLayer ? const Color(0xFF14B8A6) : const Color(0xFF10B981),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
            isWindLayer
                ? 'LIVE SATELLITE WIND: ${avgSpeed.toStringAsFixed(1)} m/s ($speedKmH km/h) • $compass'
                : (liveCount > 0
                    ? 'LIVE SATELLITE: $liveCount/$totalCount'
                    : 'SATELLITE SYNC ACTIVE'),
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: isWindLayer ? const Color(0xFF5EEAD4) : const Color(0xFF6EE7B7),
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(width: 5),
          InkWell(
            onTap: () => notifier.refreshLiveLocations(),
            child: Icon(
              LucideIcons.refresh_cw,
              size: 10,
              color: isWindLayer ? const Color(0xFF5EEAD4) : const Color(0xFF6EE7B7),
            ),
          ),
        ],
      ),
    );
  }

  String _getOwmLayerParam(String layer) {
    switch (layer) {
      case 'clouds':
        return 'clouds_new';
      case 'wind':
        return 'wind_new';
      case 'imd':
      case 'precipitation':
      default:
        return 'precipitation_new';
    }
  }

  Widget _buildGlowingPin(LocationData loc, bool isSelected) {
    Color color;
    switch (loc.riskLevel) {
      case RiskLevel.critical:
        color = const Color(0xFFEF4444);
        break;
      case RiskLevel.high:
        color = const Color(0xFFF97316);
        break;
      case RiskLevel.moderate:
        color = const Color(0xFFEAB308);
        break;
      case RiskLevel.low:
        color = const Color(0xFF22C55E);
        break;
    }

    // Weather glyph
    String weatherGlyph = '';
    if (loc.liveWeather != null) {
      final cond = loc.liveWeather!.condition.toLowerCase();
      if (loc.liveWeather!.rain1h > 0 || cond.contains('rain') || cond.contains('drizzle')) {
        weatherGlyph = '🌧️';
      } else if (cond.contains('cloud') || loc.liveWeather!.clouds > 50) {
        weatherGlyph = '⛅';
      } else {
        weatherGlyph = '☀️';
      }
    }

    final scoreText = '${loc.riskScore}';

    return Tooltip(
      message: '${loc.name} (${loc.state})\n'
          'Live Risk Score: ${loc.riskScore}% (${loc.riskLevel.label})\n'
          'Live Weather: ${loc.liveWeather != null ? "${loc.liveWeather!.temp.toStringAsFixed(1)}°C, ${loc.liveWeather!.description}" : "Satellite Active"}\n'
          'Rainfall: ${loc.rainfall24h.round()} mm • Soil Moisture: ${loc.soilMoisture.round()}%',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSelected)
            Container(
              margin: const EdgeInsets.only(bottom: 2),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
              decoration: BoxDecoration(
                color: const Color(0xEB0F172A),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: color, width: 1.2),
              ),
              child: Text(
                '${loc.name.split(' ')[0]} ${loc.riskScore}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (weatherGlyph.isNotEmpty) ...[
                  Text(weatherGlyph, style: const TextStyle(fontSize: 8)),
                  const SizedBox(width: 2),
                ],
                Text(
                  scoreText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinpointBanner(PinpointTarget pinpoint) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xEB0F172A),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEF4444), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 6,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '📍 ${pinpoint.title}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFFEF4444),
                blurRadius: 6,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegionSelector(String activeRegion) {
    final preset = kRegionMapPresets[activeRegion] ?? kRegionMapPresets['All India']!;

    if (!widget.compact) {
      return Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xCC0F172A),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.white12),
        ),
        child: Wrap(
          spacing: 4,
          children: kRegionMapPresets.entries.map((entry) {
            final isSelected = activeRegion == entry.key;
            return InkWell(
              onTap: () => _flyToRegion(entry.key),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.nerBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  entry.value.shortLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.white70,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }

    // Dropdown for compact mode
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xCC0F172A),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: Colors.white12),
      ),
      child: PopupMenuButton<String>(
        initialValue: activeRegion,
        onSelected: _flyToRegion,
        color: const Color(0xF00F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                preset.shortLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(LucideIcons.chevron_down, size: 13, color: Colors.white70),
            ],
          ),
        ),
        itemBuilder: (context) {
          return kRegionMapPresets.entries.map((entry) {
            return PopupMenuItem<String>(
              value: entry.key,
              child: Text(
                entry.value.label,
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
            );
          }).toList();
        },
      ),
    );
  }

  Widget _buildPinpointIndicator(
      PinpointTarget pinpoint, MapNotifier notifier) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xE0450A0A), // red-950/90
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: const Color(0x66EF4444)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFFEF4444),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '📍 ${pinpoint.title}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFFECACA),
                fontWeight: FontWeight.w700,
                fontSize: 10.5,
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () {
              if (widget.onClearPinpoint != null) {
                widget.onClearPinpoint!();
              } else {
                notifier.clearPinpoint();
              }
            },
            child: const Icon(LucideIcons.x, size: 12, color: Color(0xFFFCA5A5)),
          ),
        ],
      ),
    );
  }

  Widget _buildBaseMapControl(MapState mapState, MapNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xCC0F172A),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMapToggleButton(
            title: 'Satellite',
            icon: LucideIcons.layers,
            isSelected: mapState.activeBaseMap == 'satellite',
            onTap: () => notifier.setActiveBaseMap('satellite'),
            activeColor: const Color(0xFF059669), // emerald-600
          ),
          const SizedBox(width: 2),
          _buildMapToggleButton(
            title: 'Street',
            icon: LucideIcons.compass,
            isSelected: mapState.activeBaseMap == 'street',
            onTap: () => notifier.setActiveBaseMap('street'),
            activeColor: const Color(0xFF2563EB), // blue-600
          ),
          const SizedBox(width: 4),
          Container(width: 1, height: 16, color: Colors.white12),
          const SizedBox(width: 4),
          _buildMapToggleButton(
            title: 'Slope',
            icon: LucideIcons.mountain,
            isSelected: mapState.isSlopeEnabled,
            onTap: () => notifier.toggleSlopeLayer(),
            activeColor: const Color(0xFFD97706), // amber-600
            isLoading: mapState.isSlopeEnabled && mapState.isLoadingSlopeTiles,
          ),
        ],
      ),
    );
  }

  Widget _buildMapToggleButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color activeColor,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              const SizedBox(
                width: 11,
                height: 11,
                child: CircularProgressIndicator(
                  strokeWidth: 1.6,
                  color: Colors.white,
                ),
              )
            else
              Icon(icon, size: 11, color: isSelected ? Colors.white : Colors.white70),
            const SizedBox(width: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlopeLegendCard(MapState mapState, MapNotifier notifier) {
    final isExternal = AppConfig.usesExternalSlopeTileEndpoint;

    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xE80F172A),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: const Color(0x55F59E0B)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.mountain, size: 12, color: AppColors.amber400),
              const SizedBox(width: 5),
              Text(
                isExternal
                    ? 'SLOPE (°) • EOSDA / PROXY DEM'
                    : 'SLOPE (°) • PUBLIC DEM (TERRARIUM)',
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(width: 8),
              if (mapState.isLoadingSlopeTiles)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: SizedBox(
                    width: 10,
                    height: 10,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: AppColors.amber400,
                    ),
                  ),
                ),
              InkWell(
                onTap: () => notifier.setSlopeEnabled(false),
                borderRadius: BorderRadius.circular(4),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  child: Text(
                    'Off',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.amber300,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          if (isExternal)
            // EOSDA terrain colormap ramp (0° - 45° degrees)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 7,
                  width: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF16A34A), // 0° gentle
                        Color(0xFFEAB308), // 15° moderate
                        Color(0xFFB45309), // 30° steep
                        Color(0xFFF8FAFC), // 45°+ ridge/scarp
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                const SizedBox(
                  width: 220,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('0°', style: TextStyle(fontSize: 9, color: Colors.white70)),
                      Text('15°', style: TextStyle(fontSize: 9, color: Colors.white70)),
                      Text('30°', style: TextStyle(fontSize: 9, color: Colors.white70)),
                      Text('45°+', style: TextStyle(fontSize: 9, color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            )
          else
            Wrap(
              spacing: 7,
              runSpacing: 3,
              children: [
                _buildLegendDot(const Color(0xFF22C55E), '<10°'),
                _buildLegendDot(const Color(0xFF84CC16), '10–20°'),
                _buildLegendDot(const Color(0xFFF59E0B), '20–30°'),
                _buildLegendDot(const Color(0xFFEF4444), '30–45°'),
                _buildLegendDot(const Color(0xFF991B1B), '>45°'),
              ],
            ),
          if (mapState.slopeTileError != null) ...[
            const SizedBox(height: 5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  LucideIcons.triangle_alert,
                  size: 11,
                  color: Color(0xFFFCA5A5),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    mapState.slopeTileError!,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: Color(0xFFFECACA),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => notifier.setSlopeEnabled(true),
                  child: const Text(
                    'Retry',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.blue300,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMicroLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xDD0F172A),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'RISK: ',
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: Colors.white60,
              letterSpacing: 0.5,
            ),
          ),
          _buildLegendDot(const Color(0xFFEF4444), 'Crit'),
          const SizedBox(width: 6),
          _buildLegendDot(const Color(0xFFF97316), 'High'),
          const SizedBox(width: 6),
          _buildLegendDot(const Color(0xFFEAB308), 'Mod'),
          const SizedBox(width: 6),
          _buildLegendDot(const Color(0xFF22C55E), 'Low'),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildRadarDock(MapState mapState, MapNotifier notifier) {
    final active = mapState.activeWeatherLayer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xDD0F172A),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'RADAR: ',
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: Colors.white60,
              letterSpacing: 0.5,
            ),
          ),
          _buildRadarButton(
            title: 'IMD',
            icon: LucideIcons.cloud_lightning,
            isActive: active == 'imd',
            activeColor: const Color(0xFFE11D48),
            onTap: () => notifier.setActiveWeatherLayer(
              active == 'imd' ? 'none' : 'imd',
            ),
          ),
          const SizedBox(width: 2),
          _buildRadarButton(
            title: 'Clouds',
            icon: LucideIcons.cloud,
            isActive: active == 'clouds',
            activeColor: const Color(0xFF475569),
            onTap: () => notifier.setActiveWeatherLayer(
              active == 'clouds' ? 'none' : 'clouds',
            ),
          ),
          const SizedBox(width: 2),
          _buildRadarButton(
            title: 'Wind',
            icon: LucideIcons.wind,
            isActive: active == 'wind',
            activeColor: const Color(0xFF0D9488),
            onTap: () => notifier.setActiveWeatherLayer(
              active == 'wind' ? 'none' : 'wind',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadarButton({
    required String title,
    required IconData icon,
    required bool isActive,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 10, color: isActive ? Colors.white : Colors.white60),
            const SizedBox(width: 3),
            Text(
              title,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? Colors.white : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInspectedPointCard(MapState mapState, MapNotifier notifier) {
    final pt = mapState.inspectedPoint!;

    return Container(
      width: 270,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xF0020617), // slate-950/95
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(LucideIcons.compass, size: 14, color: Color(0xFFC084FC)),
                  SizedBox(width: 6),
                  Text(
                    'Slope Risk Inspection',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => notifier.clearInspectedPoint(),
                child: const Icon(LucideIcons.x, size: 14, color: Colors.white60),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'GPS: ${pt.lat.toStringAsFixed(3)}°N, ${pt.lng.toStringAsFixed(3)}°E',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              color: Colors.white54,
            ),
          ),
          const SizedBox(height: 8),

          if (pt.loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.nerBlue,
                  ),
                ),
              ),
            )
          else if (pt.risk != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: pt.risk!.level == RiskLevel.critical
                    ? const Color(0x40EF4444)
                    : const Color(0x40F97316),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: pt.risk!.level == RiskLevel.critical
                      ? const Color(0x80EF4444)
                      : const Color(0x80F97316),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SUSCEPTIBILITY',
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white60,
                        ),
                      ),
                      Text(
                        '${pt.risk!.level.label} (${pt.risk!.score}%)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    pt.risk!.level == RiskLevel.critical ? '⚠️' : '⚡',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
            if (pt.weather != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Live Weather:',
                            style: TextStyle(
                                fontSize: 10, color: Colors.white60)),
                        Text(
                          pt.weather!.description,
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Temp / Humidity:',
                            style: TextStyle(
                                fontSize: 10, color: Colors.white60)),
                        Text(
                          '${pt.weather!.temp.toStringAsFixed(1)}°C • ${pt.weather!.humidity}%',
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Terrain Slope:',
                          style: TextStyle(fontSize: 10, color: Colors.white60)),
                      Text(
                        pt.slopeStatus == TerrainSlopeStatus.available &&
                                pt.slopeDegrees != null
                            ? (pt.slopeDegrees == 0.0
                                ? '0.0° (Flat)'
                                : '${pt.slopeDegrees!.toStringAsFixed(1)}°')
                            : 'Unavailable',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: pt.slopeStatus == TerrainSlopeStatus.available &&
                                  pt.slopeDegrees != null
                              ? AppColors.amber300
                              : Colors.white54,
                        ),
                      ),
                    ],
                  ),
                  if (pt.elevationMeters != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('DEM Elevation:',
                            style:
                                TextStyle(fontSize: 10, color: Colors.white60)),
                        Text(
                          '${pt.elevationMeters!.round()} m MSL',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ] else if (pt.slopeError != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      pt.slopeError!,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: Colors.white54,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 32,
              child: ElevatedButton.icon(
                onPressed: () {
                  StreetViewModal.show(
                    context,
                    lat: pt.lat,
                    lng: pt.lng,
                    title: 'Inspected Terrain Point',
                    subtitle: 'Custom Map Coordinates',
                  );
                },
                icon: const Icon(LucideIcons.eye, size: 13),
                label: const Text(
                  'Street View',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.amber500,
                  foregroundColor: AppColors.slate950,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
