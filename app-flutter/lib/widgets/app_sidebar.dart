import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../core/constants.dart';
import '../core/i18n.dart';
import '../providers/providers.dart';

/// Navigation Sidebar matching React frontend/src/components/Sidebar.tsx
class AppSidebar extends ConsumerWidget {
  final String currentPath;
  final VoidCallback? onCloseMobile;

  const AppSidebar({
    super.key,
    required this.currentPath,
    this.onCloseMobile,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final appSettings = ref.watch(appSettingsProvider);
    final lang = appSettings.language;

    final navItems = [
      (
        path: '/',
        icon: LucideIcons.layout_dashboard,
        label: AppI18n.t(lang, 'nav.dashboard', 'Dashboard'),
      ),
      (
        path: '/risk-map',
        icon: LucideIcons.map,
        label: AppI18n.t(lang, 'nav.map', 'Pan-India GIS Map'),
      ),
      (
        path: '/ai-prediction',
        icon: LucideIcons.brain_circuit,
        label: AppI18n.t(lang, 'nav.prediction', 'AI Risk Prediction'),
      ),
      (
        path: '/alerts',
        icon: LucideIcons.bell,
        label: AppI18n.t(lang, 'nav.alerts', 'Early Warnings & Alerts'),
      ),
      (
        path: '/reports',
        icon: LucideIcons.clipboard_list,
        label: AppI18n.t(lang, 'nav.reports', 'Field Incident Reports'),
      ),
      (
        path: '/analytics',
        icon: LucideIcons.chart_bar,
        label: AppI18n.t(lang, 'nav.analytics', 'Geomorphic Analytics'),
      ),
      (
        path: '/about',
        icon: LucideIcons.info,
        label: AppI18n.t(lang, 'nav.architecture', 'System Architecture'),
      ),
      (
        path: '/login',
        icon: LucideIcons.shield_check,
        label: authState.isAuthenticated && authState.currentUser != null
            ? AppI18n.t(lang, 'nav.profile', 'Officer Command Portal')
            : AppI18n.t(lang, 'nav.login', 'Officer Sign In'),
      ),
    ];

    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: AppColors.slate950,
        border: Border(
          right: BorderSide(color: Color(0xFF1E293B), width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Top Brand Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.nerBlue, Color(0xFF6366F1)],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.nerBlue.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text('🇮🇳', style: TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppI18n.t(lang, 'app.title', 'BHARAT-LENS'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            AppI18n.t(lang, 'app.subtitle', 'National Disaster System'),
                            style: const TextStyle(
                              color: AppColors.blue400,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppI18n.t(
                    lang,
                    'app.prototype',
                    'Smart India Hackathon 2026 Prototype • GSI & NDMA Alignment',
                  ),
                  style: const TextStyle(
                    color: AppColors.slate400,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Color(0xFF1E293B), height: 1),

          // 2. Navigation Items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              itemCount: navItems.length,
              itemBuilder: (context, index) {
                final item = navItems[index];
                final isActive = currentPath == item.path;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: () {
                        onCloseMobile?.call();
                        context.go(item.path);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.nerBlue : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: AppColors.nerBlue.withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              size: 17,
                              color: isActive ? Colors.white : AppColors.slate400,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  color: isActive ? Colors.white : AppColors.slate300,
                                  fontSize: 12.5,
                                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 3. Officer Session Widget at Bottom
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              border: Border(
                top: BorderSide(color: Color(0xFF1E293B), width: 1),
              ),
            ),
            child: authState.isAuthenticated && authState.currentUser != null
                ? Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B132B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.nerBlue, Color(0xFF4338CA)],
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            authState.currentUser!.avatarInitials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                authState.currentUser!.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: AppColors.emerald500,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      authState.currentUser!.role,
                                      style: const TextStyle(
                                        color: AppColors.emerald500,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(LucideIcons.log_out, size: 15, color: AppColors.slate400),
                          tooltip: AppI18n.t(lang, 'auth.sign_out', 'Sign Out'),
                          onPressed: () {
                            ref.read(authProvider.notifier).logout();
                            context.go('/login');
                          },
                        ),
                      ],
                    ),
                  )
                : InkWell(
                    onTap: () => context.go('/login'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.nerBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.nerBlue.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(LucideIcons.shield_check, size: 16, color: AppColors.blue400),
                              const SizedBox(width: 8),
                              Text(
                                AppI18n.t(lang, 'auth.officer_login', 'Officer Portal'),
                                style: const TextStyle(
                                  color: AppColors.blue400,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.blue500.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'LOGIN',
                              style: TextStyle(
                                color: AppColors.blue300,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),

          // 4. System & API Status Footer Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Column(
                children: [
                  _buildStatusRow(
                    label: 'Google Maps API:',
                    value: AppI18n.t(lang, 'common.integrated', 'Integrated'),
                    valueColor: AppColors.emerald500,
                    dotColor: AppColors.emerald500,
                  ),
                  const SizedBox(height: 6),
                  _buildStatusRow(
                    label: 'OpenWeatherMap:',
                    value: AppI18n.t(lang, 'common.live_telemetry', 'Live Telemetry'),
                    valueColor: AppColors.blue400,
                    dotColor: AppColors.blue400,
                  ),
                  const SizedBox(height: 6),
                  _buildStatusRow(
                    label: AppI18n.t(lang, 'common.pan_india_stations', 'Pan-India Stations:'),
                    value: AppI18n.t(lang, 'common.monitored', '30+ Monitored'),
                    valueColor: AppColors.amber400,
                    dotColor: null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow({
    required String label,
    required String value,
    required Color valueColor,
    Color? dotColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.slate400,
            fontSize: 10.5,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
