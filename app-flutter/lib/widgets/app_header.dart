import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../core/constants.dart';
import '../core/i18n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import 'report_modal.dart';

/// AppHeader component matching React Header.tsx and dashboard_verified.png
class AppHeader extends ConsumerStatefulWidget {
  final VoidCallback? onOpenSidebar;

  const AppHeader({
    super.key,
    this.onOpenSidebar,
  });

  @override
  ConsumerState<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends ConsumerState<AppHeader> {
  bool _showTicker = true;

  void _openLanguagePicker(BuildContext context, String currentLang) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.slate900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: const BorderSide(color: AppColors.slate800),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppI18n.t(
                  currentLang,
                  'select.language',
                  'Select Indian Language',
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.nerBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '11 Indic',
                  style: TextStyle(
                    color: AppColors.blue400,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 340,
            height: 400,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: AppI18n.languages.length,
              separatorBuilder: (_, _) =>
                  const Divider(color: AppColors.slate800, height: 1),
              itemBuilder: (context, index) {
                final lang = AppI18n.languages[index];
                final isSelected = lang.code == currentLang;
                return ListTile(
                  dense: true,
                  selected: isSelected,
                  selectedTileColor: AppColors.nerBlue.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  title: Text(
                    lang.nativeName,
                    style: TextStyle(
                      color: isSelected ? AppColors.blue400 : Colors.white,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    lang.region,
                    style: const TextStyle(
                      color: AppColors.slate400,
                      fontSize: 11,
                    ),
                  ),
                  trailing: Text(
                    lang.name,
                    style: TextStyle(
                      color: isSelected ? AppColors.blue400 : AppColors.slate400,
                      fontSize: 11,
                    ),
                  ),
                  onTap: () {
                    ref.read(appSettingsProvider.notifier).setLanguage(lang.code);
                    Navigator.of(dialogCtx).pop();
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _openOfficerProfileMenu(BuildContext context, UserProfile officer) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          contentPadding: EdgeInsets.zero,
          content: SizedBox(
            width: 310,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F766E),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          officer.avatarInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              officer.name,
                              style: const TextStyle(
                                color: AppColors.slate900,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              officer.email,
                              style: const TextStyle(
                                color: AppColors.slate500,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  color: const Color(0xFFF8FAFC),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Role:', style: TextStyle(color: AppColors.slate500, fontSize: 11)),
                          Text(officer.role, style: const TextStyle(color: AppColors.nerBlue, fontWeight: FontWeight.bold, fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Badge ID:', style: TextStyle(color: AppColors.slate500, fontSize: 11)),
                          Text(officer.badgeId, style: const TextStyle(color: AppColors.emerald600, fontWeight: FontWeight.bold, fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Clearance:', style: TextStyle(color: AppColors.slate500, fontSize: 11)),
                          Text(officer.clearanceLevel, style: const TextStyle(color: AppColors.slate800, fontWeight: FontWeight.bold, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                ListTile(
                  dense: true,
                  leading: const Icon(LucideIcons.shield_check, size: 16, color: AppColors.nerBlue),
                  title: const Text('Switch Officer Profile / Command Portal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.of(dialogCtx).pop();
                    context.go('/login?switch=true');
                  },
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(LucideIcons.log_out, size: 16, color: AppColors.red600),
                  title: const Text('Sign Out of Terminal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.red600)),
                  onTap: () {
                    Navigator.of(dialogCtx).pop();
                    ref.read(authProvider.notifier).logout();
                    context.go('/login');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openReportModal(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => const Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ReportModal(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appSettings = ref.watch(appSettingsProvider);
    final alertsState = ref.watch(alertsProvider);
    final authState = ref.watch(authProvider);
    final reportsState = ref.watch(reportsProvider);
    final isOffline = reportsState.isOffline;
    final lang = appSettings.language;
    final currentLangObj = AppI18n.getLanguage(lang);

    final unreviewedCount = alertsState.alerts.where((a) => !a.isReviewed).length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Top Emergency Ticker Marquee
        if (_showTicker)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFDC2626), Color(0xFFE11D48), Color(0xFFB91C1C)],
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.triangle_alert, color: Color(0xFFB91C1C), size: 12),
                      const SizedBox(width: 4),
                      Text(
                        AppI18n.t(lang, 'emergency.broadcast', 'CRITICAL NDMA ALERT'),
                        style: const TextStyle(
                          color: Color(0xFFB91C1C),
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppI18n.t(
                      lang,
                      'broadcast.ticker',
                      'High risk of slope failure reported in Wayanad, Joshimath, and Ramban NH-44 corridors. Heavy precipitation active.',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),

                // Sound Alert Toggle Button
                InkWell(
                  onTap: () {
                    final nextState = !appSettings.emergencyAudioEnabled;
                    ref.read(appSettingsProvider.notifier).toggleEmergencyAudio();
                    if (nextState) {
                      soundService.playEmergencyAlert();
                    }
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: appSettings.emergencyAudioEnabled
                          ? AppColors.amber400
                          : const Color(0x99991B1B),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: appSettings.emergencyAudioEnabled
                            ? AppColors.amber300
                            : const Color(0xFFEF4444),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          appSettings.emergencyAudioEnabled
                              ? LucideIcons.volume_2
                              : LucideIcons.volume_x,
                          size: 12,
                          color: appSettings.emergencyAudioEnabled
                              ? AppColors.slate950
                              : Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${AppI18n.t(lang, 'audio.alert', 'Sound Alert')}: ${appSettings.emergencyAudioEnabled ? 'ON' : 'OFF'}',
                          style: TextStyle(
                            color: appSettings.emergencyAudioEnabled
                                ? AppColors.slate950
                                : Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Dismiss ticker button
                InkWell(
                  onTap: () => setState(() => _showTicker = false),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Text('×', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),

        // 2. Main Header Bar
        Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
            ),
          ),
          child: Row(
            children: [
              // Left: Mobile Hamburger or Title Branding
              if (widget.onOpenSidebar != null)
                IconButton(
                  icon: const Icon(LucideIcons.menu, size: 20, color: AppColors.slate700),
                  tooltip: 'Navigation Menu',
                  onPressed: widget.onOpenSidebar,
                ),

              InkWell(
                onTap: () => context.go('/'),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1E293B), AppColors.nerBlue],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🇮🇳', style: TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Text(
                              AppI18n.t(lang, 'app.title', 'BHARAT-LENS'),
                              style: const TextStyle(
                                color: AppColors.slate900,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: AppColors.nerBlue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                AppI18n.t(lang, 'app.subtitle', 'National Disaster System'),
                                style: const TextStyle(
                                  color: AppColors.nerBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          AppI18n.t(
                            lang,
                            'app.tagline',
                            'National Landslide Early Warning & Geospatial Surveillance System',
                          ),
                          style: const TextStyle(
                            color: AppColors.slate400,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Right Controls Bar
              // 0. Region Filter (Desktop)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.map_pin, size: 13, color: AppColors.slate400),
                    const SizedBox(width: 4),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: ref.watch(dashboardProvider).selectedRegion,
                        isDense: true,
                        style: const TextStyle(
                          color: AppColors.slate700,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'All India', child: Text('🇮🇳 All India')),
                          DropdownMenuItem(value: 'Western Himalayas', child: Text('🏔️ Western Himalayas')),
                          DropdownMenuItem(value: 'Western Ghats', child: Text('🌊 Western Ghats')),
                          DropdownMenuItem(value: 'North-East', child: Text('🌲 North-East')),
                          DropdownMenuItem(value: 'Eastern Ghats', child: Text('⛰️ Eastern Ghats')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            ref.read(dashboardProvider.notifier).setSelectedRegion(val);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // A. Satellite / Offline Cache Toggle
              InkWell(
                onTap: () {
                  ref.read(reportsProvider.notifier).toggleOffline();
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isOffline
                        ? AppColors.amber400.withValues(alpha: 0.15)
                        : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isOffline
                          ? AppColors.amber400
                          : const Color(0xFFBBF7D0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isOffline
                              ? AppColors.amber500
                              : AppColors.emerald500,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        isOffline ? LucideIcons.wifi_off : LucideIcons.satellite,
                        size: 13,
                        color: isOffline
                            ? const Color(0xFFB45309)
                            : const Color(0xFF15803D),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isOffline
                            ? AppI18n.t(lang, 'offline.cache', 'Offline Cache')
                            : AppI18n.t(
                                lang,
                                'satellites.online',
                                'Satellites Online',
                              ),
                        style: TextStyle(
                          color: isOffline
                              ? const Color(0xFFB45309)
                              : const Color(0xFF15803D),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // B. Indic Language Dropdown
              InkWell(
                onTap: () => _openLanguagePicker(context, lang),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.globe, size: 14, color: AppColors.nerBlue),
                      const SizedBox(width: 6),
                      Text(
                        currentLangObj.nativeName,
                        style: const TextStyle(
                          color: AppColors.slate800,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(LucideIcons.chevron_down, size: 12, color: AppColors.slate500),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // C. Notification Bell with Count Badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.bell, size: 19, color: AppColors.slate700),
                    tooltip: AppI18n.t(lang, 'alerts.active', 'Active Alerts'),
                    onPressed: () => context.go('/alerts'),
                  ),
                  if (unreviewedCount > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.red600,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                        alignment: Alignment.center,
                        child: Text(
                          '$unreviewedCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 8),

              // D. Officer Profile Pill (Matching dashboard_verified.png)
              if (authState.isAuthenticated && authState.currentUser != null)
                InkWell(
                  onTap: () => _openOfficerProfileMenu(context, authState.currentUser!),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F766E),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            authState.currentUser!.avatarInitials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              authState.currentUser!.name,
                              style: const TextStyle(
                                color: AppColors.slate900,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              authState.currentUser!.role,
                              style: const TextStyle(
                                color: AppColors.slate500,
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        const Icon(LucideIcons.chevron_down, size: 12, color: AppColors.slate500),
                      ],
                    ),
                  ),
                )
              else
                InkWell(
                  onTap: () => context.go('/login'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.nerNavy,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.log_in, size: 13, color: AppColors.blue400),
                        const SizedBox(width: 6),
                        Text(
                          AppI18n.t(lang, 'auth.officer_login', 'Officer Login'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(width: 10),

              // E. Global Report Incident Button (Blue Pill)
              ElevatedButton.icon(
                onPressed: () => _openReportModal(context),
                icon: const Icon(LucideIcons.shield_alert, size: 14),
                label: Text(
                  AppI18n.t(lang, 'report.incident', 'Report Incident'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.nerBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
