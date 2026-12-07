import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/report_modal.dart';
import '../widgets/risk_map_component.dart';

/// Pan-India Disaster Risk Monitoring Dashboard Screen.
/// Command center with high-level telemetry, active alert counts,
/// blocked corridors, spotlight weather stations, and embedded GIS map.
/// Matches frontend/src/pages/Dashboard.tsx.
class DashboardScreen extends ConsumerStatefulWidget {
  final bool showAppBar;
  const DashboardScreen({super.key, this.showAppBar = false});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final dashState = ref.watch(dashboardProvider);
    final dashNotifier = ref.read(dashboardProvider.notifier);
    final alertsState = ref.watch(alertsProvider);
    final reportsState = ref.watch(reportsProvider);

    final activeAlertsCount = alertsState.alerts
        .where((a) =>
            !a.isReviewed &&
            (dashState.selectedRegion == 'All India' ||
                a.region.label == dashState.selectedRegion))
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // slate-50
      appBar: widget.showAppBar ? _buildAppBar() : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Banner & Quick Controls
                _buildTopBanner(),

                const SizedBox(height: 16),

                // Region Filter Bar
                _buildRegionFilterBar(dashState, dashNotifier),

                const SizedBox(height: 20),

                // Top 5 Key Metrics Cards
                _buildKeyMetrics(dashState, activeAlertsCount, reportsState.reports.length),

                const SizedBox(height: 24),

                // Mid Section: GIS Map + Live Weather & Alert Feed
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 950) {
                      return Column(
                        children: [
                          _buildEmbeddedMapCard(dashState, dashNotifier),
                          const SizedBox(height: 20),
                          _buildRightSidebar(dashState, dashNotifier, alertsState.alerts),
                        ],
                      );
                    } else {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: _buildEmbeddedMapCard(dashState, dashNotifier),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 2,
                            child: _buildRightSidebar(dashState, dashNotifier, alertsState.alerts),
                          ),
                        ],
                      );
                    }
                  },
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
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
              'National Command Center',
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
          onPressed: () => context.go('/risk-map'),
          icon: const Icon(LucideIcons.map, size: 16),
          label: const Text('GIS Map'),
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

  Widget _buildTopBanner() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 650;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment:
              isMobile ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: AppColors.nerBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'NATIONAL LANDSLIDE EARLY WARNING',
                          style: TextStyle(
                            color: AppColors.nerBlue,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const Text(
                        'Geological Survey of India & NDMA Integrated Command',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.slate400,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Pan-India Disaster Risk Monitoring Dashboard',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.slate900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Live multi-sensor geotechnical and OpenWeatherMap satellite surveillance across high-vulnerability hill corridors.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.slate500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () => ReportModal.show(context),
              icon: const Icon(LucideIcons.shield_alert,
                  size: 14, color: Color(0xFFFCA5A5)),
              label: const Text(
                'Report Incident',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.nerBlue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                elevation: 1,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRegionFilterBar(
      DashboardState state, DashboardNotifier notifier) {
    final regions = [
      {'key': 'All India', 'label': '🇮🇳 All India Overview'},
      {'key': 'Western Himalayas', 'label': '🏔️ Western Himalayas'},
      {'key': 'Western Ghats', 'label': '🌊 Western Ghats & Konkan'},
      {'key': 'North-East', 'label': '🌲 North-Eastern Region'},
      {'key': 'Eastern Ghats', 'label': '⛰️ Eastern Ghats'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: regions.map((reg) {
          final isSelected = state.selectedRegion == reg['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => notifier.setSelectedRegion(reg['key']!),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.nerNavy : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: isSelected ? AppColors.nerNavy : AppColors.slate200,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x06000000),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  reg['label']!,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.slate700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildKeyMetrics(
      DashboardState state, int activeAlertsCount, int reportsCount) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth < 600
            ? constraints.maxWidth
            : (constraints.maxWidth < 950
                ? (constraints.maxWidth - 12) / 2
                : (constraints.maxWidth - 48) / 5);

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: cardWidth,
              child: _buildStatsCard(
                title: 'CRITICAL & HIGH RISK',
                value: state.highRiskCount.toString(),
                trend: '${state.criticalCount} Critical hotspots',
                icon: LucideIcons.triangle_alert,
                color: const Color(0xFFEF4444),
                bg: const Color(0xFFFEF2F2),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatsCard(
                title: 'ACTIVE ALERTS',
                value: activeAlertsCount.toString(),
                trend: 'Real-time threshold breaches',
                icon: LucideIcons.bell,
                color: const Color(0xFFF97316),
                bg: const Color(0xFFFFF7ED),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatsCard(
                title: 'FIELD INCIDENTS',
                value: reportsCount.toString(),
                trend: 'Citizens & Field Officers',
                icon: LucideIcons.users,
                color: const Color(0xFF3B82F6),
                bg: const Color(0xFFEFF6FF),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatsCard(
                title: 'BLOCKED CORRIDORS',
                value: state.blockedRoadsCount.toString(),
                trend: 'Immediate clearance req.',
                icon: LucideIcons.navigation,
                color: const Color(0xFFF59E0B),
                bg: const Color(0xFFFFFBEB),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatsCard(
                title: 'MONITORED STATIONS',
                value: state.monitoredStationsCount.toString(),
                trend: 'Telemetry sensors active',
                icon: LucideIcons.activity,
                color: const Color(0xFF10B981),
                bg: const Color(0xFFECFDF5),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsCard({
    required String title,
    required String value,
    required String trend,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate400,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.slate900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            trend,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: AppColors.slate400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmbeddedMapCard(
      DashboardState state, DashboardNotifier notifier) {
    return Container(
      height: 480,
      decoration: BoxDecoration(
        color: const Color(0xFF020617), // slate-950
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate800),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: const Color(0xFF0F172A), // slate-900
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Flexible(
                        child: Text(
                          'Pan-India Geospatial Risk Surveillance',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          state.selectedRegion,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => context.go('/risk-map'),
                  child: const Row(
                    children: [
                      Text(
                        'Full Screen GIS →',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF60A5FA), // blue-400
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RiskMapComponent(
              compact: true,
              selectedRegion: state.selectedRegion,
              onRegionChange: (reg) => notifier.setSelectedRegion(reg),
              onMarkerClick: (loc) => context.go('/risk-map'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightSidebar(
      DashboardState state, DashboardNotifier notifier, List<Alert> alerts) {
    return Column(
      children: [
        // Live Weather Feed Card
        _buildLiveWeatherCard(state, notifier),

        const SizedBox(height: 16),

        // Critical Warning Feed Card
        _buildCriticalWarningCard(alerts),
      ],
    );
  }

  Widget _buildLiveWeatherCard(
      DashboardState state, DashboardNotifier notifier) {
    final weather = state.liveWeather;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(LucideIcons.cloud_rain,
                            size: 15, color: AppColors.nerBlue),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            weather != null
                                ? 'Live Weather Feed (${weather.source})'
                                : 'Live Weather Feed (Satellite Telemetry)',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.slate900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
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
                    const SizedBox(height: 2),
                    const Text(
                      'Direct IMD / OpenWeatherMap satellite sensor feed',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isLoadingWeather)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.nerBlue,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Quick Station Selector Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: kSpotlightStations.map((station) {
                final isSelected = state.activeSpotlight.name == station.name;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () => notifier.setActiveSpotlight(station),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color:
                            isSelected ? AppColors.nerBlue : AppColors.slate100,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        station.name.split(',')[0],
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.slate700,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          if (weather != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.slate100),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${weather.name}, IN',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.slate500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${weather.temp.toStringAsFixed(1)}°C',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppColors.slate900,
                        ),
                      ),
                      Text(
                        weather.description,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.slate600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Rainfall Telemetry',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.slate400,
                        ),
                      ),
                      Text(
                        weather.rain1h > 0
                            ? '${weather.rain1h.toStringAsFixed(1)} mm/hr'
                            : 'Trace rain',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.nerBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(LucideIcons.droplets,
                                size: 12, color: Color(0xFF3B82F6)),
                            SizedBox(width: 4),
                            Text('Humidity',
                                style: TextStyle(
                                    fontSize: 10.5, color: AppColors.slate500)),
                          ],
                        ),
                        Text('${weather.humidity}%',
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.slate800)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(LucideIcons.wind,
                                size: 12, color: Color(0xFF0D9488)),
                            SizedBox(width: 4),
                            Text('Wind',
                                style: TextStyle(
                                    fontSize: 10.5, color: AppColors.slate500)),
                          ],
                        ),
                        Text('${weather.windSpeed.toStringAsFixed(1)} m/s',
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.slate800)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ] else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Fetching OpenWeatherMap telemetry...',
                  style: TextStyle(fontSize: 11, color: AppColors.slate400),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCriticalWarningCard(List<Alert> alerts) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Critical Warning Feed',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                ),
              ),
              InkWell(
                onTap: () => context.go('/alerts'),
                child: Text(
                  'View All (${alerts.length})',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nerBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...alerts.take(3).map((alert) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2), // red-50
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: const Color(0xFFFEE2E2)), // red-100
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${alert.region.label.toUpperCase()} • ${alert.level.label.toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFB91C1C), // red-700
                        ),
                      ),
                      Text(
                        alert.time,
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: AppColors.slate400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alert.reason,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate800,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
