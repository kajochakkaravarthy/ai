import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/report_modal.dart';
import '../widgets/risk_map_component.dart';
import '../widgets/street_view_modal.dart';

/// Full-Screen National Landslide GIS Risk Map Screen.
/// Interactive multi-hazard geospatial surveillance with live satellite
/// layers, Nominatim geocoder pinpointer, and geotechnical station drawer.
/// Matches frontend/src/pages/RiskMap.tsx.
class RiskMapScreen extends ConsumerStatefulWidget {
  final bool showAppBar;
  const RiskMapScreen({super.key, this.showAppBar = false});

  @override
  ConsumerState<RiskMapScreen> createState() => _RiskMapScreenState();
}

class _RiskMapScreenState extends ConsumerState<RiskMapScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchDropdownOpen = _searchFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapProvider);
    final mapNotifier = ref.read(mapProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // slate-50
      appBar: widget.showAppBar ? _buildAppBar() : null,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Header & Filter Controls
            _buildTopControls(mapState, mapNotifier),

            const SizedBox(height: 12),

            // Map View & Selected Location Drawer
            Expanded(
              child: Stack(
                children: [
                  // Full Map Canvas
                  Positioned.fill(
                    child: RiskMapComponent(
                      onMarkerClick: (loc) => mapNotifier.selectLocation(loc),
                      selectedRegion: mapState.regionFilter,
                      onRegionChange: (reg) => mapNotifier.setRegionFilter(reg),
                      pinpointLocation: mapState.pinpointLocation,
                      onClearPinpoint: () => mapNotifier.clearPinpoint(),
                    ),
                  ),

                  // Search Suggestions Overlay Dropdown
                  if (_isSearchDropdownOpen &&
                      mapState.searchResults.isNotEmpty)
                    Positioned(
                      top: 4,
                      left: 10,
                      width: 380,
                      child: _buildSearchDropdown(mapState, mapNotifier),
                    ),

                  // Selected Station Geotechnical Detail Drawer
                  if (mapState.selectedLocation != null)
                    Positioned(
                      top: 10,
                      right: 10,
                      bottom: 10,
                      width: 380,
                      child: _buildStationDrawer(mapState, mapNotifier),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.nerBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🇮🇳', style: TextStyle(fontSize: 14)),
                SizedBox(width: 6),
                Text(
                  'BHARAT-LENS',
                  style: TextStyle(
                    color: AppColors.nerBlue,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Flexible(
            child: Text(
              'National GIS Risk Map',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.slate900,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: () => context.go('/'),
          icon: const Icon(LucideIcons.layout_dashboard, size: 16),
          label: const Text('Dashboard'),
        ),
        const SizedBox(width: 4),
        TextButton.icon(
          onPressed: () => context.go('/ai-prediction'),
          icon: const Icon(LucideIcons.brain_circuit, size: 16),
          label: const Text('AI Lab'),
        ),
        const SizedBox(width: 4),
        TextButton.icon(
          onPressed: () => context.go('/alerts'),
          icon: const Icon(LucideIcons.bell, size: 16),
          label: const Text('Alerts'),
        ),
        const SizedBox(width: 4),
        TextButton.icon(
          onPressed: () => context.go('/reports'),
          icon: const Icon(LucideIcons.clipboard_list, size: 16),
          label: const Text('Reports'),
        ),
        const SizedBox(width: 4),
        TextButton.icon(
          onPressed: () => context.go('/analytics'),
          icon: const Icon(LucideIcons.chart_bar, size: 16),
          label: const Text('Analytics'),
        ),
        const SizedBox(width: 4),
        TextButton.icon(
          onPressed: () => context.go('/login'),
          icon: const Icon(LucideIcons.shield_check, size: 16),
          label: const Text('Portal'),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildTopControls(MapState mapState, MapNotifier mapNotifier) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: AppColors.nerBlue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'PAN-INDIA GIS ENGINE',
                              style: TextStyle(
                                color: AppColors.nerBlue,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const Text(
                            'Geological Survey of India (GSI) & OWM Live Telemetry',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.slate400,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'National Landslide GIS Risk Map',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.slate900,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                // Autocomplete Search Bar
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.slate200),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x06000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Icon(LucideIcons.search,
                              size: 15, color: AppColors.slate400),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate800,
                            ),
                            decoration: const InputDecoration(
                              hintText:
                                  'Search location (e.g. Ooty, Munnar, Shimla)...',
                              hintStyle: TextStyle(
                                fontSize: 12,
                                color: AppColors.slate400,
                              ),
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 10),
                            ),
                            onChanged: (val) {
                              mapNotifier.setSearchQuery(val);
                              setState(() {
                                _isSearchDropdownOpen = true;
                              });
                            },
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(LucideIcons.x, size: 14),
                            onPressed: () {
                              _searchController.clear();
                              mapNotifier.clearSearch();
                              setState(() {
                                _isSearchDropdownOpen = false;
                              });
                            },
                            color: AppColors.slate400,
                            splashRadius: 16,
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Risk Level Pills
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Row(
                    children: ['All', 'Critical', 'High', 'Moderate', 'Low'].map((f) {
                      final isSelected = mapState.riskFilter == f;
                      Color activeColor = AppColors.nerNavy;
                      if (f == 'Critical') activeColor = const Color(0xFFDC2626);
                      if (f == 'High') activeColor = const Color(0xFFEA580C);
                      if (f == 'Moderate') activeColor = const Color(0xFFCA8A04);
                      if (f == 'Low') activeColor = const Color(0xFF16A34A);

                      return InkWell(
                        onTap: () => mapNotifier.setRiskFilter(f),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? activeColor : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(
                            f,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.slate600,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchDropdown(MapState mapState, MapNotifier mapNotifier) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 280),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: mapState.searchResults.length,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, color: AppColors.slate100),
        itemBuilder: (context, idx) {
          final res = mapState.searchResults[idx];

          return InkWell(
            onTap: () {
              _searchController.text = res.title;
              mapNotifier.selectSearchResult(res);
              setState(() {
                _isSearchDropdownOpen = false;
              });
              _searchFocusNode.unfocus();
            },
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: res.isMonitoredStation
                          ? const Color(0xFFFEF3C7) // amber-100
                          : const Color(0xFFEFF6FF), // blue-100
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      res.isMonitoredStation
                          ? LucideIcons.shield_alert
                          : LucideIcons.map_pin,
                      size: 13,
                      color: res.isMonitoredStation
                          ? const Color(0xFFD97706)
                          : AppColors.nerBlue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          res.title,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate900,
                          ),
                        ),
                        Text(
                          res.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.slate400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (res.stationData != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: res.stationData!.riskLevel == RiskLevel.critical
                            ? const Color(0xFFFEE2E2)
                            : const Color(0xFFFFEDD5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${res.stationData!.riskLevel.label} (${res.stationData!.riskScore}%)',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: res.stationData!.riskLevel ==
                                  RiskLevel.critical
                              ? const Color(0xFFB91C1C)
                              : const Color(0xFFC2410C),
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'GIS Pin',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nerBlue,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStationDrawer(MapState mapState, MapNotifier mapNotifier) {
    final loc = mapState.selectedLocation!;
    final weather = mapState.selectedLocationWeather;

    Color badgeBg;
    switch (loc.riskLevel) {
      case RiskLevel.critical:
        badgeBg = const Color(0xFFDC2626); // red-600
        break;
      case RiskLevel.high:
        badgeBg = const Color(0xFFF97316); // orange-500
        break;
      case RiskLevel.moderate:
        badgeBg = const Color(0xFFEAB308); // yellow-500
        break;
      case RiskLevel.low:
        badgeBg = const Color(0xFF16A34A); // green-600
        break;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drawer Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${loc.region.label.toUpperCase()} • ${loc.state.toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.nerBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loc.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.slate900,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.x, size: 16),
                  onPressed: () => mapNotifier.clearSelectedLocation(),
                  color: AppColors.slate400,
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Risk Susceptibility Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LANDSLIDE SUSCEPTIBILITY',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          '${loc.riskLevel.label} Risk Zone',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Updated: ${loc.lastUpdated}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${loc.riskScore}%',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Live Weather Feed
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(LucideIcons.cloud_rain,
                                size: 13, color: AppColors.nerBlue),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                weather != null
                                    ? 'Live Weather Telemetry (${weather.source})'
                                    : 'Live Satellite Weather Telemetry',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.slate800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'LIVE',
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF15803D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (mapState.isLoadingLocationWeather)
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            color: AppColors.nerBlue,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (weather != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricTile(
                              'Temp', '${weather.temp.toStringAsFixed(1)}°C'),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildMetricTile(
                              'Humidity', '${weather.humidity}%'),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildMetricTile(
                              'Rainfall',
                              weather.rain1h > 0
                                  ? '${weather.rain1h.toStringAsFixed(1)} mm/h'
                                  : '${loc.rainfall24h.round()} mm'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Condition: ${weather.description}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.slate600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(LucideIcons.wind,
                                size: 12, color: Color(0xFF0D9488)),
                            const SizedBox(width: 4),
                            Text(
                              '${weather.windSpeed.toStringAsFixed(1)} m/s (${(weather.windSpeed * 3.6).toStringAsFixed(1)} km/h) • ${weather.windCompassDirection} (${weather.windDeg.round()}°)',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0D9488),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (weather.windGust != null && weather.windGust! > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'Gusts: ${weather.windGust!.toStringAsFixed(1)} m/s (${(weather.windGust! * 3.6).toStringAsFixed(1)} km/h)',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF14B8A6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ] else
                    Text(
                      'Live satellite atmospheric link: ${loc.rainfall24h.round()} mm rain recorded.',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.slate500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Geotechnical Profile
            const Text(
              'GEOTECHNICAL & TOPOGRAPHIC PROFILE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.slate400,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),

            _buildFactorBar(
              label: 'Observed Precipitation (24h)',
              value: (loc.rainfall24h / 200.0).clamp(0.0, 1.0),
              text: '${loc.rainfall24h.round()} mm',
              isCritical: loc.rainfall24h > 150,
            ),
            const SizedBox(height: 6),
            _buildFactorBar(
              label: 'Soil Pore-Water Saturation',
              value: (loc.soilMoisture / 100.0).clamp(0.0, 1.0),
              text: '${loc.soilMoisture.round()}%',
              isCritical: loc.soilMoisture > 80,
            ),
            const SizedBox(height: 6),
            _buildFactorBar(
              label: 'Slope Gradient Angle',
              value: loc.slope != null ? (loc.slope! / 45.0).clamp(0.0, 1.0) : 0.0,
              text: loc.slope != null
                  ? (loc.slope == 0.0
                      ? '0.0° (Flat)'
                      : '${loc.slope!.toStringAsFixed(1)}°')
                  : 'Unavailable',
              isCritical: (loc.slope ?? 0.0) > 35,
            ),

            const SizedBox(height: 14),

            // Corridor Vulnerability Box
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Column(
                children: [
                  if (loc.criticalCorridor != null) ...[
                    _buildCorridorRow(
                        'National Corridor', loc.criticalCorridor!),
                    const Divider(height: 10, color: AppColors.slate200),
                  ],
                  _buildCorridorRow(
                      'Elevation', '${loc.elevation.round()} m MSL'),
                  const Divider(height: 10, color: AppColors.slate200),
                  _buildCorridorRow(
                      'Slide History', '${loc.historicalIncidents} events'),
                  const Divider(height: 10, color: AppColors.slate200),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Transit Status',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.slate500)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: loc.roadStatus == 'Blocked'
                              ? const Color(0xFFFEE2E2)
                              : (loc.roadStatus == 'Restricted'
                                  ? const Color(0xFFFFEDD5)
                                  : const Color(0xFFDCFCE7)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          loc.roadStatus,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: loc.roadStatus == 'Blocked'
                                ? const Color(0xFFB91C1C)
                                : (loc.roadStatus == 'Restricted'
                                    ? const Color(0xFFC2410C)
                                    : const Color(0xFF15803D)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // NDMA / GSI Advisory Notice
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(LucideIcons.info,
                          size: 13, color: AppColors.nerBlue),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'NDMA / GSI Advisory Notice',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    loc.riskLevel == RiskLevel.critical
                        ? 'Immediate hillside evacuation protocol active. Divert heavy goods vehicles from cut sections and deploy SDRF clearance units.'
                        : (loc.riskLevel == RiskLevel.high
                            ? 'Elevated slope saturation detected. Night transit restricted. Maintenance machines stationed at critical bottleneck curves.'
                            : 'Normal transit conditions with continuous multi-sensor geotechnical monitoring.'),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF1E40AF),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Street View Panorama Action (Station & Searched Pinpoint)
            OutlinedButton.icon(
              onPressed: () {
                StreetViewModal.show(
                  context,
                  lat: loc.lat,
                  lng: loc.lng,
                  title: loc.name,
                  subtitle: '${loc.state} • ${loc.region.label}',
                );
              },
              icon: const Icon(LucideIcons.eye,
                  size: 14, color: AppColors.amber500),
              label: const Text(
                'Open Street View Panorama',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.slate900,
                backgroundColor: const Color(0xFFFFFBEB),
                side: const BorderSide(color: Color(0xFFFCD34D)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Report Button
            ElevatedButton.icon(
              onPressed: () => ReportModal.show(context),
              icon: const Icon(LucideIcons.shield_alert,
                  size: 14, color: Color(0xFFFCA5A5)),
              label: const Text(
                'File Incident Report for This Location',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.nerNavy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 9.5, color: AppColors.slate400)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate800)),
        ],
      ),
    );
  }

  Widget _buildFactorBar({
    required String label,
    required double value,
    required String text,
    required bool isCritical,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppColors.slate600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(text,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isCritical
                      ? const Color(0xFFDC2626)
                      : AppColors.slate800,
                )),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 6,
            backgroundColor: AppColors.slate100,
            valueColor: AlwaysStoppedAnimation<Color>(
              isCritical ? const Color(0xFFEF4444) : AppColors.nerBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCorridorRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.slate500)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.slate800,
            ),
          ),
        ),
      ],
    );
  }
}
