import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/constants.dart';
import '../providers/providers.dart';

/// AnalyticsScreen: National Geomorphic Analytics & Spatial Hazard Trends.
/// Replicates frontend/src/pages/Analytics.tsx with fl_chart visualization.
class AnalyticsScreen extends ConsumerStatefulWidget {
  final bool showAppBar;
  const AnalyticsScreen({super.key, this.showAppBar = false});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  final List<String> _regions = [
    'All India',
    'Western Himalayas',
    'Western Ghats',
    'North-East',
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(analyticsProvider);

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: widget.showAppBar ? _buildAppBar() : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header & Region Filter Toolbar
                _buildHeader(state),

                const SizedBox(height: 20),

                // Summary Telemetry KPI Cards
                _buildSummaryKpis(state),

                const SizedBox(height: 24),

                // Row 1: Dual-Axis Rainfall vs Risk & State Hazard Ranking
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 920) {
                      return Column(
                        children: [
                          _buildRainfallVsRiskChart(state),
                          const SizedBox(height: 20),
                          _buildStateHazardRanking(state),
                        ],
                      );
                    } else {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildRainfallVsRiskChart(state)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildStateHazardRanking(state)),
                        ],
                      );
                    }
                  },
                ),

                const SizedBox(height: 24),

                // Row 2: Monsoon Seasonal Dynamics & Critical Hill Hotspots
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 980) {
                      return Column(
                        children: [
                          _buildSeasonalDynamicsChart(state),
                          const SizedBox(height: 20),
                          _buildTopHotspotsList(state),
                        ],
                      );
                    } else {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: _buildSeasonalDynamicsChart(state)),
                          const SizedBox(width: 20),
                          Expanded(flex: 2, child: _buildTopHotspotsList(state)),
                        ],
                      );
                    }
                  },
                ),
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
          InkWell(
            onTap: () => context.go('/'),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Container(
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
          ),
          const SizedBox(width: 10),
          const Flexible(
            child: Text(
              'Geomorphic Analytics',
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
          onPressed: () => context.go('/login'),
          icon: const Icon(LucideIcons.shield_check, size: 16),
          label: const Text('Portal'),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildHeader(AnalyticsState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 740;

        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.nerBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'NATIONAL GEOMORPHIC ANALYTICS',
                style: TextStyle(
                  color: AppColors.nerBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.activity, color: AppColors.nerBlue, size: 24),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Pan-India Landslide Analytics & Trends',
                    style: TextStyle(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      letterSpacing: -0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Geospatial correlation of precipitation triggers, regolith shear failure, and historical slide recurrence.',
              style: TextStyle(color: AppColors.slate500, fontSize: 13),
            ),
          ],
        );

        final filterButtons = Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.slate200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: _regions.map((reg) {
                final isSelected = state.selectedRegion == reg;
                final prefix = reg == 'All India'
                    ? '🇮🇳 '
                    : reg == 'Western Himalayas'
                        ? '🏔️ '
                        : reg == 'Western Ghats'
                            ? '🌊 '
                            : '🌲 ';

                return Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: InkWell(
                    key: Key('region_filter_$reg'),
                    onTap: () {
                      ref.read(analyticsProvider.notifier).setSelectedRegion(reg);
                    },
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.nerNavy : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        '$prefix$reg',
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.slate600,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: 14),
              filterButtons,
            ],
          );
        } else {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: 16),
              filterButtons,
            ],
          );
        }
      },
    );
  }

  Widget _buildSummaryKpis(AnalyticsState state) {
    final highestLoc = state.highestRiskLocation;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth < 640 ? 2 : 4;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: constraints.maxWidth < 640 ? 1.4 : 1.7,
          children: [
            _buildKpiCard(
              title: 'PEAK HAZARD SECTOR',
              value: highestLoc != null
                  ? '${highestLoc.name.split('(')[0].split(',')[0]} (${highestLoc.riskScore}%)'
                  : 'N/A',
              subtext: highestLoc?.state ?? 'Sector Telemetry',
              valueColor: AppColors.red700,
              icon: LucideIcons.triangle_alert,
              iconColor: AppColors.red700,
              bgColor: const Color(0xFFFEF2F2),
              borderColor: const Color(0xFFFECACA),
            ),
            _buildKpiCard(
              title: 'CRITICAL HIGHWAYS BLOCKED',
              value: '${state.blockedCorridorsCount} Corridors',
              subtext: 'Transit Intercepted',
              valueColor: const Color(0xFFC2410C),
              icon: LucideIcons.map_pin,
              iconColor: const Color(0xFFEA580C),
              bgColor: const Color(0xFFFFF7ED),
              borderColor: const Color(0xFFFED7AA),
            ),
            _buildKpiCard(
              title: 'MEAN SOIL SATURATION',
              value: '${state.meanSoilSaturation.toStringAsFixed(1)}%',
              subtext: 'Regolith Pore-Water Index',
              valueColor: AppColors.nerBlue,
              icon: LucideIcons.droplets,
              iconColor: AppColors.nerBlue,
              bgColor: const Color(0xFFEFF6FF),
              borderColor: const Color(0xFFBFDBFE),
            ),
            _buildKpiCard(
              title: 'REGIONAL RISK INDEX',
              value: '${state.averageRiskScore.toStringAsFixed(1)}%',
              subtext: 'Composite GSI ML Metric',
              valueColor: AppColors.slate900,
              icon: LucideIcons.trending_up,
              iconColor: AppColors.nerNavy,
              bgColor: Colors.white,
              borderColor: AppColors.slate200,
            ),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtext,
    required Color valueColor,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.slate400,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    letterSpacing: 0.4,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: iconColor, size: 15),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontWeight: FontWeight.w900,
              fontSize: 18,
              letterSpacing: -0.4,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtext,
            style: const TextStyle(
              color: AppColors.slate500,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // --- Chart 1: Rainfall vs Landslide Risk Bar Chart ---

  Widget _buildRainfallVsRiskChart(AnalyticsState state) {
    final list = state.rainfallVsRisk;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rainfall (24h) vs Landslide Susceptibility',
                      style: TextStyle(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Comparing observed downpour with ML risk index',
                      style: TextStyle(color: AppColors.slate400, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.nerBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  state.selectedRegion,
                  style: const TextStyle(
                    color: AppColors.nerBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Legend
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: Color(0xFF3B82F6), label: '24h Rainfall (mm)'),
              SizedBox(width: 16),
              _LegendItem(color: Color(0xFFEF4444), label: 'Risk Score (%)'),
            ],
          ),

          const SizedBox(height: 16),

          // FlChart BarChart
          SizedBox(
            height: 240,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 200,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF1E293B),
                    tooltipPadding: const EdgeInsets.all(8),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final item = list[groupIndex];
                      final isRain = rodIndex == 0;
                      return BarTooltipItem(
                        '${item.name}\n${isRain ? "Rainfall: ${rod.toY.toInt()}mm" : "Risk: ${rod.toY.toInt()}%"}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: 50,
                      getTitlesWidget: (val, meta) => Text(
                        '${val.toInt()}',
                        style: const TextStyle(color: AppColors.slate400, fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx >= 0 && idx < list.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              list[idx].name,
                              style: const TextStyle(
                                color: AppColors.slate600,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 50,
                  getDrawingHorizontalLine: (val) => FlLine(
                    color: AppColors.slate200.withValues(alpha: 0.6),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: list.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;

                  return BarChartGroupData(
                    x: idx,
                    barRods: [
                      BarChartRodData(
                        toY: item.rainfall,
                        color: const Color(0xFF3B82F6),
                        width: 12,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: item.riskScore,
                        color: const Color(0xFFEF4444),
                        width: 12,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Chart 2: State-by-State Landslide Hazard Ranking ---

  Widget _buildStateHazardRanking(AnalyticsState state) {
    final ranks = state.stateHazardData;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'State Landslide Hazard Ranking',
                      style: TextStyle(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Composite vulnerability across key hill states',
                      style: TextStyle(color: AppColors.slate400, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Text(
                  'GSI National Baseline',
                  style: TextStyle(
                    color: AppColors.slate600,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Ranked Horizontal Bars
          Column(
            children: ranks.map((item) {
              final ratio = item.score / 100.0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  children: [
                    SizedBox(
                      width: 82,
                      child: Text(
                        item.state,
                        style: const TextStyle(
                          color: AppColors.slate700,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Container(
                            height: 16,
                            decoration: BoxDecoration(
                              color: AppColors.slate100,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: ratio,
                            child: Container(
                              height: 16,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFB923C), Color(0xFFEA580C)],
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${item.score}%',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Color(0xFFC2410C),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- Chart 3: Monsoon Seasonal Dynamics Area Chart ---

  Widget _buildSeasonalDynamicsChart(AnalyticsState state) {
    final list = state.seasonalDynamics;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.trending_up,
                            color: AppColors.nerBlue, size: 18),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Monsoon Seasonal Incidence Curves (India)',
                            style: TextStyle(
                              color: AppColors.slate900,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Historical seasonal frequency across Indian corridors',
                      style: TextStyle(color: AppColors.slate400, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Legend
          const Wrap(
            spacing: 16,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              _LegendItem(color: Color(0xFF3B82F6), label: 'Western Ghats'),
              _LegendItem(color: Color(0xFFEF4444), label: 'Western Himalayas'),
              _LegendItem(color: Color(0xFFF59E0B), label: 'North-East'),
            ],
          ),

          const SizedBox(height: 16),

          // FlChart LineChart Area Chart
          SizedBox(
            height: 240,
            child: LineChart(
              LineChartData(
                maxY: 75,
                minY: 0,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF1E293B),
                    tooltipPadding: const EdgeInsets.all(8),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final month = list[spot.x.toInt()].month;
                        final String region;
                        if (spot.barIndex == 0) {
                          region = 'Western Ghats';
                        } else if (spot.barIndex == 1) {
                          region = 'Western Himalayas';
                        } else {
                          region = 'North-East';
                        }

                        return LineTooltipItem(
                          '$month - $region: ${spot.y.toInt()} incidents',
                          TextStyle(
                            color: spot.bar.color,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 20,
                      getTitlesWidget: (val, meta) => Text(
                        '${val.toInt()}',
                        style: const TextStyle(color: AppColors.slate400, fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: 1,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx >= 0 && idx < list.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              list[idx].month,
                              style: const TextStyle(color: AppColors.slate600, fontSize: 10),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (val) => FlLine(
                    color: AppColors.slate200.withValues(alpha: 0.6),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  // Western Ghats
                  LineChartBarData(
                    spots: list.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value.westernGhats);
                    }).toList(),
                    isCurved: true,
                    color: const Color(0xFF3B82F6),
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                    ),
                  ),
                  // Western Himalayas
                  LineChartBarData(
                    spots: list.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value.westernHimalayas);
                    }).toList(),
                    isCurved: true,
                    color: const Color(0xFFEF4444),
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                    ),
                  ),
                  // North-East
                  LineChartBarData(
                    spots: list.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value.northEast);
                    }).toList(),
                    isCurved: true,
                    color: const Color(0xFFF59E0B),
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Card 4: Top Critical Hotspots ---

  Widget _buildTopHotspotsList(AnalyticsState state) {
    final hotspots = state.topCriticalHotspots;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(LucideIcons.triangle_alert,
                        color: AppColors.red700, size: 16),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Critical Hill Hotspots',
                        style: TextStyle(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Score >80%',
                style: TextStyle(color: AppColors.slate400, fontSize: 11),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Column(
            children: hotspots.asMap().entries.map((entry) {
              final idx = entry.key;
              final loc = entry.value;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.slate100),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${idx + 1}',
                              style: const TextStyle(
                                color: AppColors.red700,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.name.split(',')[0],
                                  style: const TextStyle(
                                    color: AppColors.slate900,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${loc.state} • ${loc.slope != null ? '${loc.slope!.toStringAsFixed(1)}°' : 'N/A'} slope',
                                  style: const TextStyle(
                                    color: AppColors.slate400,
                                    fontSize: 10,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${loc.riskScore}%',
                          style: const TextStyle(
                            color: AppColors.red700,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          loc.riskLevel.label.toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFFEF4444),
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 8),

          // Intercept Highway footer
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.slate100, width: 1),
              ),
            ),
            child: const Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Critical Highway Intercepts:',
                  style: TextStyle(color: AppColors.slate500, fontSize: 11),
                ),
                SizedBox(width: 8),
                Text(
                  'NH-44, NH-07, NH-10, NH-66',
                  style: TextStyle(
                    color: AppColors.slate700,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.slate600,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
