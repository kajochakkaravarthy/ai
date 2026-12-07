import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';

/// AlertsScreen: Real-time Pan-India Landslide Alerts & Early Warnings.
/// Replicates frontend/src/pages/Alerts.tsx with high visual fidelity.
class AlertsScreen extends ConsumerStatefulWidget {
  final bool showAppBar;
  const AlertsScreen({super.key, this.showAppBar = false});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  final List<String> _levelFilters = ['All', 'Critical', 'High'];
  final List<String> _regions = [
    'All India',
    'Western Himalayas',
    'Western Ghats',
    'North-East',
  ];

  @override
  Widget build(BuildContext context) {
    final alertsState = ref.watch(alertsProvider);
    final appSettings = ref.watch(appSettingsProvider);
    final currentLanguage = SarvamService.languageMap[appSettings.language] ??
        SarvamService.languageMap['en']!;

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: widget.showAppBar ? _buildAppBar() : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header & Filter Toolbar
                _buildHeader(alertsState),

                const SizedBox(height: 18),

                // Indic Audio Grid Banner
                _buildIndicVoiceBanner(alertsState, currentLanguage),

                const SizedBox(height: 20),

                // Alert Cards List
                _buildAlertList(alertsState, currentLanguage),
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
              'Early Warning System',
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
        IconButton(
          tooltip: 'Toggle emergency siren audio tone',
          onPressed: () {
            ref.read(appSettingsProvider.notifier).toggleEmergencyAudio();
            soundService.playEmergencyAlert();
          },
          icon: const Icon(LucideIcons.siren, color: AppColors.red700, size: 20),
        ),
        TextButton.icon(
          onPressed: () => context.go('/'),
          icon: const Icon(LucideIcons.layout_dashboard, size: 16),
          label: const Text('Dashboard'),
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

  Widget _buildHeader(AlertsState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 740;

        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: const Text(
                'NATIONAL EARLY WARNING BROADCAST',
                style: TextStyle(
                  color: AppColors.red700,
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
                Icon(LucideIcons.bell, color: AppColors.nerBlue, size: 26),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Pan-India Landslide Alerts & Warnings',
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
              'Real-time threshold breaches across Himalayan, Western Ghats, and North-Eastern corridors.',
              style: TextStyle(color: AppColors.slate500, fontSize: 13),
            ),
          ],
        );

        final filterBar = Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Region dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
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
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: state.regionFilter,
                  isDense: true,
                  style: const TextStyle(
                    color: AppColors.slate700,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  items: _regions.map((reg) {
                    final prefix = reg == 'All India'
                        ? '🇮🇳 '
                        : reg == 'Western Himalayas'
                            ? '🏔️ '
                            : reg == 'Western Ghats'
                                ? '🌊 '
                                : '🌲 ';
                    return DropdownMenuItem(
                      value: reg,
                      child: Text('$prefix$reg'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(alertsProvider.notifier).setRegionFilter(val);
                    }
                  },
                ),
              ),
            ),

            // Severity level selector pills
            Container(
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: _levelFilters.map((lvl) {
                  final isSelected = state.levelFilter == lvl;
                  final Color activeBg;
                  if (lvl == 'Critical') {
                    activeBg = AppColors.red700;
                  } else if (lvl == 'High') {
                    activeBg = AppColors.amber500;
                  } else {
                    activeBg = AppColors.nerNavy;
                  }

                  return InkWell(
                    onTap: () {
                      ref.read(alertsProvider.notifier).setLevelFilter(lvl);
                    },
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isSelected ? activeBg : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        lvl,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.slate600,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: 14),
              filterBar,
            ],
          );
        } else {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: 16),
              filterBar,
            ],
          );
        }
      },
    );
  }

  Widget _buildIndicVoiceBanner(
      AlertsState state, SarvamLanguage currentLanguage) {
    final filtered = state.filteredAlerts;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F172A), // Slate 900
            Color(0xFF1E1B4B), // Indigo 950
            Color(0xFF172554), // Blue 950
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: const Color(0xFF3730A3).withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 640;

          final bannerContent = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.nerBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                      color: AppColors.nerBlue.withValues(alpha: 0.3)),
                ),
                child: const Icon(LucideIcons.radio,
                    color: Color(0xFF60A5FA), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(LucideIcons.sparkles,
                            color: Color(0xFFFBBF24), size: 14),
                        const SizedBox(width: 6),
                        const Text(
                          'INDIC VOICE ADVISORY GRID',
                          style: TextStyle(
                            color: Color(0xFF93C5FD),
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: const Color(0xFF818CF8)
                                    .withValues(alpha: 0.3)),
                          ),
                          child: const Text(
                            'Sarvam Bulbul:v3',
                            style: TextStyle(
                              color: Color(0xFFC7D2FE),
                              fontSize: 9,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Natural speech advisories ready in ${currentLanguage.nativeName} (${currentLanguage.name}) for first-responders and disaster control rooms across 11 Indian languages.',
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final broadcastButton = ElevatedButton.icon(
            key: const Key('broadcast_priority_alert_button'),
            onPressed: filtered.isEmpty
                ? null
                : () {
                    final first = filtered.first;
                    final loc = MockData.riskLocations.firstWhere(
                      (l) => l.id == first.locationId,
                      orElse: () => MockData.riskLocations.first,
                    );
                    final speechText =
                        'High priority broadcast: ${first.level.label} landslide warning in ${loc.name}. ${first.reason}. Action required: ${first.recommendedAction}';

                    ref.read(alertsProvider.notifier).toggleVoiceAlert(
                          alertId: first.id,
                          speechText: speechText,
                          languageCode: currentLanguage.code,
                        );
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.nerBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            icon: const Icon(LucideIcons.volume_2, size: 15),
            label: const Text(
              'Broadcast Priority Alert',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          );

          if (isMobile) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bannerContent,
                const SizedBox(height: 14),
                Align(alignment: Alignment.centerRight, child: broadcastButton),
              ],
            );
          } else {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: bannerContent),
                const SizedBox(width: 16),
                broadcastButton,
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildAlertList(AlertsState state, SarvamLanguage currentLanguage) {
    final filtered = state.filteredAlerts;

    if (filtered.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(48),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.shield_alert,
                color: AppColors.slate300, size: 48),
            const SizedBox(height: 12),
            const Text(
              'No Active Alerts',
              style: TextStyle(
                color: AppColors.slate800,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'All sensor telemetry within safety thresholds for the selected filter.',
              style: TextStyle(color: AppColors.slate400, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Column(
      children: filtered.map((alert) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _buildAlertCard(alert, state, currentLanguage),
        );
      }).toList(),
    );
  }

  Widget _buildAlertCard(
      Alert alert, AlertsState state, SarvamLanguage currentLanguage) {
    final isCritical = alert.level == RiskLevel.critical;
    final isPlaying = state.playingAlertId == alert.id;
    final loc = MockData.riskLocations.firstWhere(
      (l) => l.id == alert.locationId,
      orElse: () => MockData.riskLocations.first,
    );

    // Border and background styling
    final Color borderColor;
    final List<BoxShadow> boxShadows;
    final Color cardBg;

    if (alert.isReviewed) {
      borderColor = AppColors.slate200;
      cardBg = const Color(0xFFF8FAFC);
      boxShadows = [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];
    } else if (isCritical) {
      borderColor = const Color(0xFFFCA5A5); // red-300
      cardBg = Colors.white;
      boxShadows = [
        BoxShadow(
          color: AppColors.red700.withValues(alpha: 0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
    } else {
      borderColor = const Color(0xFFFED7AA); // orange-200
      cardBg = Colors.white;
      boxShadows = [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: borderColor, width: isCritical && !alert.isReviewed ? 1.5 : 1),
        boxShadow: boxShadows,
      ),
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 680;

          final mainContent = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tags Row
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Severity Pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: isCritical
                          ? const Color(0xFFFEE2E2)
                          : const Color(0xFFFFEDD5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${alert.level.label.toUpperCase()} ALERT',
                      style: TextStyle(
                        color: isCritical
                            ? AppColors.red700
                            : const Color(0xFFC2410C),
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),

                  // Region Tag
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: AppColors.slate100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      alert.region.label,
                      style: const TextStyle(
                        color: AppColors.slate700,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),

                  // Time
                  Text(
                    alert.time,
                    style: const TextStyle(
                      color: AppColors.slate400,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),

                  // Reviewed Badge
                  if (alert.isReviewed)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.circle_check_big,
                              color: Color(0xFF047857), size: 12),
                          SizedBox(width: 4),
                          Text(
                            'Reviewed by NDRF',
                            style: TextStyle(
                              color: Color(0xFF047857),
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 10),

              // Station Name & State
              Text(
                '${loc.name} (${loc.state})',
                style: const TextStyle(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),

              if (loc.criticalCorridor != null) ...[
                const SizedBox(height: 3),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                        color: AppColors.slate500, fontSize: 12),
                    children: [
                      const TextSpan(text: 'Intercept Highway: '),
                      TextSpan(
                        text: loc.criticalCorridor,
                        style: const TextStyle(
                          color: AppColors.slate800,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Hazard Trigger Analysis Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hazard Trigger Analysis:',
                      style: TextStyle(
                        color: AppColors.slate700,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      alert.reason,
                      style: const TextStyle(
                        color: AppColors.slate600,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Recommended Mitigation Protocol Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isCritical
                      ? const Color(0xFFFEF2F2)
                      : const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: isCritical
                        ? const Color(0xFFFECACA)
                        : const Color(0xFFFED7AA),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      LucideIcons.shield_alert,
                      color: isCritical
                          ? AppColors.red700
                          : const Color(0xFFC2410C),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recommended Mitigation Protocol:',
                            style: TextStyle(
                              color: isCritical
                                  ? const Color(0xFF991B1B)
                                  : const Color(0xFF9A3412),
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            alert.recommendedAction,
                            style: TextStyle(
                              color: isCritical
                                  ? const Color(0xFF7F1D1D)
                                  : const Color(0xFF7C2D12),
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          // Action Buttons
          final actionButtons = Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Voice Broadcast Button
              ElevatedButton.icon(
                key: Key('voice_alert_button_${alert.id}'),
                onPressed: () {
                  final speechText =
                      '${alert.level.label} landslide warning in ${loc.name}. ${alert.reason}. Action required: ${alert.recommendedAction}';
                  ref.read(alertsProvider.notifier).toggleVoiceAlert(
                        alertId: alert.id,
                        speechText: speechText,
                        languageCode: currentLanguage.code,
                      );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPlaying ? AppColors.amber500 : Colors.white,
                  foregroundColor:
                      isPlaying ? Colors.white : AppColors.slate700,
                  side: BorderSide(
                    color: isPlaying
                        ? const Color(0xFFD97706)
                        : AppColors.slate200,
                  ),
                  elevation: isPlaying ? 2 : 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: Icon(
                  isPlaying ? LucideIcons.volume_x : LucideIcons.volume_2,
                  size: 15,
                  color: isPlaying ? Colors.white : AppColors.nerBlue,
                ),
                label: Text(
                  isPlaying
                      ? 'Stop Voice'
                      : 'Voice (${currentLanguage.nativeName})',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const SizedBox(height: 8),

              // View on GIS Map Button
              OutlinedButton.icon(
                key: Key('gis_map_button_${alert.id}'),
                onPressed: () => context.go('/risk-map'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.slate700,
                  side: const BorderSide(color: AppColors.slate300),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(LucideIcons.map,
                    size: 14, color: AppColors.nerBlue),
                label: const Text(
                  'View on GIS Map',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
                ),
              ),

              if (!alert.isReviewed) ...[
                const SizedBox(height: 8),
                // Mark Reviewed Button
                ElevatedButton.icon(
                  key: Key('mark_reviewed_button_${alert.id}'),
                  onPressed: () {
                    ref.read(alertsProvider.notifier).markAlertReviewed(alert.id);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.nerNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  icon: const Icon(LucideIcons.circle_check_big,
                      size: 14, color: AppColors.emerald500),
                  label: const Text(
                    'Mark Reviewed',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
              ],
            ],
          );

          if (isMobile) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                mainContent,
                const SizedBox(height: 16),
                actionButtons,
              ],
            );
          } else {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: mainContent),
                const SizedBox(width: 18),
                SizedBox(width: 175, child: actionButtons),
              ],
            );
          }
        },
      ),
    );
  }
}
