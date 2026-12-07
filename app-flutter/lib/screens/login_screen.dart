import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../core/constants.dart';
import '../core/i18n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Officer Command Portal / Login Screen
/// Implements full parity with frontend/src/pages/Login.tsx
class LoginScreen extends ConsumerStatefulWidget {
  final bool initialSwitchMode;

  const LoginScreen({
    super.key,
    this.initialSwitchMode = false,
  });

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late String _selectedPresetKey;
  late TextEditingController _emailOrBadgeController;
  late TextEditingController _passwordController;
  late TextEditingController _otpCodeController;
  bool _showPassword = false;
  bool _enable2FA = false;
  bool _rememberMe = true;
  bool _showHelpModal = false;

  @override
  void initState() {
    super.initState();
    _selectedPresetKey = 'gsi';
    final initialPreset = MockData.presetUsers[_selectedPresetKey]!;
    _emailOrBadgeController = TextEditingController(text: initialPreset.email);
    _passwordController = TextEditingController(text: '••••••••••••');
    _otpCodeController = TextEditingController(text: '849201');

    if (widget.initialSwitchMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(authProvider.notifier).setSwitchingProfile(true);
      });
    }
  }

  @override
  void dispose() {
    _emailOrBadgeController.dispose();
    _passwordController.dispose();
    _otpCodeController.dispose();
    super.dispose();
  }

  void _handleSelectPreset(String key) {
    setState(() {
      _selectedPresetKey = key;
      final user = MockData.presetUsers[key];
      if (user != null) {
        _emailOrBadgeController.text = user.email;
        _passwordController.text = 'LandslideSecure2026!';
      }
    });
    ref.read(authProvider.notifier).clearMessages();
  }

  Future<void> _handleLoginSubmit() async {
    final authNotifier = ref.read(authProvider.notifier);
    final success = await authNotifier.loginWithCredentials(
      emailOrBadge: _emailOrBadgeController.text,
      password: _passwordController.text,
      enable2FA: _enable2FA,
      otpCode: _otpCodeController.text,
      rememberMe: _rememberMe,
      fallbackPresetKey: _selectedPresetKey,
    );

    if (success && mounted) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) {
        context.go('/');
      }
    }
  }

  Future<void> _handleQuickLogin(String presetKey) async {
    _handleSelectPreset(presetKey);
    final authNotifier = ref.read(authProvider.notifier);
    final success = await authNotifier.quickLogin(presetKey);

    if (success && mounted) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) {
        context.go('/');
      }
    }
  }

  Future<void> _handleJanParichaySSO() async {
    final authNotifier = ref.read(authProvider.notifier);
    final success = await authNotifier.ssoLogin(_selectedPresetKey);

    if (success && mounted) {
      await Future.delayed(const Duration(milliseconds: 750));
      if (mounted) {
        context.go('/');
      }
    }
  }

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
              const Text(
                'Select Indian Language',
                style: TextStyle(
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
            width: 320,
            height: 380,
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

  LinearGradient _getAvatarGradient(String key) {
    switch (key) {
      case 'gsi':
        return const LinearGradient(
          colors: [AppColors.emerald500, Color(0xFF0F766E)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        );
      case 'ndma':
        return const LinearGradient(
          colors: [AppColors.nerBlue, Color(0xFF4338CA)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        );
      case 'sdrf':
        return const LinearGradient(
          colors: [AppColors.amber500, Color(0xFFC2410C)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        );
      case 'citizen':
        return const LinearGradient(
          colors: [AppColors.rose600, Color(0xFFBE185D)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        );
      default:
        return const LinearGradient(
          colors: [AppColors.nerBlue, AppColors.indigo600],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final appSettings = ref.watch(appSettingsProvider);
    final currentLangInfo = AppI18n.getLanguage(appSettings.language);

    final showActiveDossier = authState.isAuthenticated &&
        authState.currentUser != null &&
        !authState.isSwitchingProfile;

    return Scaffold(
      backgroundColor: AppColors.slate950,
      body: Stack(
        children: [
          // Ambient Glow Background
          Positioned(
            top: -120,
            left: -120,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.nerBlue.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            top: 200,
            right: -100,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.indigo600.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: 200,
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.emerald500.withValues(alpha: 0.08),
              ),
            ),
          ),

          // Main Column Layout
          Column(
            children: [
              // 1. Top Warning Marquee Banner
              _buildMarqueeBanner(appSettings.emergencyAudioEnabled),

              // 2. Top Header Navigation Bar
              _buildHeader(authState, currentLangInfo),

              // 3. Main Scrollable Container
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: showActiveDossier
                          ? _buildAuthenticatedDossier(authState.currentUser!)
                          : _buildTwoColumnPortal(authState),
                    ),
                  ),
                ),
              ),

              // 4. Footer
              _buildFooter(),
            ],
          ),

          // Security Clearance Help Modal Dialog
          if (_showHelpModal) _buildHelpModalOverlay(),
        ],
      ),
    );
  }

  // 1. Marquee Banner
  Widget _buildMarqueeBanner(bool emergencyAudioEnabled) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.red600, AppColors.rose600, AppColors.red700],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.triangle_alert, color: AppColors.red700, size: 12),
                SizedBox(width: 4),
                Text(
                  'CRITICAL NDMA ALERT',
                  style: TextStyle(
                    color: AppColors.red700,
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'High risk of slope failure reported in Wayanad, Joshimath, and Ramban NH-44 corridors. Heavy precipitation active.',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 11,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              ref.read(appSettingsProvider.notifier).toggleEmergencyAudio();
            },
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: emergencyAudioEnabled
                    ? AppColors.amber400
                    : AppColors.red700.withValues(alpha: 0.6),
                border: Border.all(
                  color: emergencyAudioEnabled
                      ? AppColors.amber400
                      : AppColors.red500,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.radio,
                    color: emergencyAudioEnabled ? AppColors.slate950 : Colors.white,
                    size: 11,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Sirens: ${emergencyAudioEnabled ? 'ON' : 'OFF'}',
                    style: TextStyle(
                      color: emergencyAudioEnabled ? AppColors.slate950 : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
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

  // 2. Header
  Widget _buildHeader(AuthState authState, LanguageInfo currentLang) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.slate950.withValues(alpha: 0.8),
        border: const Border(
          bottom: BorderSide(color: AppColors.slate800, width: 1),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final isMedium = constraints.maxWidth >= 640;

          return Row(
            children: [
              // Brand Logo
              Flexible(
                child: InkWell(
                  onTap: () => context.go(authState.isAuthenticated ? '/' : '/login'),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.nerNavy, AppColors.nerBlue],
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        alignment: Alignment.center,
                        child: const Text('🇮🇳', style: TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'BHARAT-LENS',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                if (isMedium) ...[
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.nerBlue.withValues(alpha: 0.2),
                                        border: Border.all(color: AppColors.nerBlue.withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'NATIONAL DISASTER SYSTEM',
                                        style: TextStyle(
                                          color: AppColors.blue400,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 9,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (isWide)
                              const Text(
                                'Geological Survey of India & NDMA Integrated Command',
                                style: TextStyle(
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
              ),

              const Spacer(),

              // Telemetry Pill (hidden on smaller screens)
              if (isMedium) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.slate900,
                    border: Border.all(color: AppColors.slate800),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.emerald400,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Satellites Online',
                        style: TextStyle(
                          color: AppColors.slate300,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
              ],

              // Language Dropdown
              InkWell(
                onTap: () => _openLanguagePicker(context, currentLang.code),
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.slate900,
                    border: Border.all(color: AppColors.slate800),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.globe, color: AppColors.blue400, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        currentLang.nativeName,
                        style: const TextStyle(
                          color: AppColors.slate300,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Dashboard link or Restricted indicator
              if (authState.isAuthenticated)
                InkWell(
                  onTap: () => context.go('/'),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.slate900,
                      border: Border.all(color: AppColors.slate800),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.arrow_left, color: AppColors.slate300, size: 14),
                        SizedBox(width: 6),
                        Text(
                          'Dashboard',
                          style: TextStyle(
                            color: AppColors.slate200,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.amber500.withValues(alpha: 0.1),
                    border: Border.all(color: AppColors.amber500.withValues(alpha: 0.3)),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.lock, color: AppColors.amber400, size: 13),
                      SizedBox(width: 6),
                      Text(
                        'Access Restricted',
                        style: TextStyle(
                          color: AppColors.amber400,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // 3. Authenticated Dossier View
  Widget _buildAuthenticatedDossier(UserProfile user) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 680),
      decoration: BoxDecoration(
        color: AppColors.slate900.withValues(alpha: 0.95),
        border: Border.all(color: AppColors.slate800),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top accent gradient line
          Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.emerald500, AppColors.nerBlue, AppColors.indigo600],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppRadius.xl),
                topRight: Radius.circular(AppRadius.xl),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              children: [
                // Session status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.emerald500.withValues(alpha: 0.12),
                    border: Border.all(color: AppColors.emerald500.withValues(alpha: 0.3)),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.circle_check_big, color: AppColors.emerald400, size: 14),
                      SizedBox(width: 6),
                      Text(
                        'ACTIVE COMMAND TERMINAL SESSION',
                        style: TextStyle(
                          color: AppColors.emerald400,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                const Text(
                  'Terminal Operational & Authorized',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your security clearance token is currently active. You have full access to GIS monitoring, AI early warnings, and emergency dispatches.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.slate400,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 24),

                // Officer Profile Dossier Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.slate950.withValues(alpha: 0.8),
                    border: Border.all(color: AppColors.slate800),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: _getAvatarGradient(_selectedPresetKey),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              user.avatarInitials,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        user.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.nerBlue.withValues(alpha: 0.2),
                                        border: Border.all(color: AppColors.nerBlue.withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        user.role,
                                        style: const TextStyle(
                                          color: AppColors.blue400,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  user.email,
                                  style: const TextStyle(
                                    color: AppColors.slate400,
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      const Divider(color: AppColors.slate800, height: 1),
                      const SizedBox(height: 16),

                      // 2x2 Details Grid
                      Row(
                        children: [
                          Expanded(
                            child: _buildDossierField(
                              'Badge Identifier',
                              user.badgeId,
                              valueColor: AppColors.emerald400,
                              isMonospace: true,
                            ),
                          ),
                          Expanded(
                            child: _buildDossierField(
                              'Clearance Level',
                              user.clearanceLevel,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDossierField(
                              'Disaster Sector',
                              user.assignedRegion,
                            ),
                          ),
                          Expanded(
                            child: _buildDossierField(
                              'Organization',
                              user.organization,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () => context.go('/'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.nerBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        icon: const Icon(LucideIcons.arrow_right, size: 16),
                        label: const Text(
                          'Enter National Command Dashboard',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        ref.read(authProvider.notifier).setSwitchingProfile(true);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.slate300,
                        backgroundColor: AppColors.slate800,
                        side: const BorderSide(color: AppColors.slate700),
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      icon: const Icon(LucideIcons.user_check, size: 16, color: AppColors.blue400),
                      label: const Text(
                        'Switch Officer Role',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      onPressed: () {
                        ref.read(authProvider.notifier).logout();
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.red500.withValues(alpha: 0.15),
                        foregroundColor: AppColors.red500,
                        side: BorderSide(color: AppColors.red500.withValues(alpha: 0.3)),
                        padding: const EdgeInsets.all(12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      icon: const Icon(LucideIcons.log_out, size: 18),
                      tooltip: 'Log Out',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDossierField(String label, String value,
      {Color? valueColor, bool isMonospace = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: AppColors.slate500,
            fontWeight: FontWeight.bold,
            fontSize: 9,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.slate200,
            fontWeight: FontWeight.w600,
            fontSize: 12,
            fontFamily: isMonospace ? 'monospace' : null,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // 4. Two-Column Portal (Unauthenticated or Switch Mode)
  Widget _buildTwoColumnPortal(AuthState authState) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 840;

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: _buildLeftInfoColumn()),
              const SizedBox(width: 32),
              Expanded(flex: 7, child: _buildRightAuthCard(authState)),
            ],
          );
        } else {
          return Column(
            children: [
              _buildLeftInfoColumn(),
              const SizedBox(height: 24),
              _buildRightAuthCard(authState),
            ],
          );
        }
      },
    );
  }

  // Left Column: Intelligence Context & Live Telemetry
  Widget _buildLeftInfoColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Directive badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.nerBlue.withValues(alpha: 0.12),
            border: Border.all(color: AppColors.nerBlue.withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.shield_check, color: AppColors.blue400, size: 14),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'NATIONAL DISASTER MANAGEMENT DIRECTIVE • SIH 2026',
                  style: TextStyle(
                    color: AppColors.blue400,
                    fontWeight: FontWeight.bold,
                    fontSize: 9,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        const Text(
          'Disaster Command & Intelligence Operations Portal',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 28,
            letterSpacing: -0.5,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Unified mission-critical gateway providing authenticated early warning controls, ISRO Bhuvan GIS telemetry, and automated AI slope-failure threshold calibrations.',
          style: TextStyle(
            color: AppColors.slate400,
            fontSize: 13,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 24),

        // Live Command Network Telemetry Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.slate900.withValues(alpha: 0.8),
            border: Border.all(color: AppColors.slate800),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(LucideIcons.radio, color: AppColors.emerald400, size: 14),
                      SizedBox(width: 6),
                      Text(
                        'ACTIVE MISSION TELEMETRY',
                        style: TextStyle(
                          color: AppColors.slate400,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.emerald500.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'NOMINAL',
                      style: TextStyle(
                        color: AppColors.emerald400,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: AppColors.slate800, height: 1),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildTelemetryBlock(
                      'Earth Observation',
                      'INSAT-3DR + Sentinel-1',
                      '● 4 Feeds Active',
                      AppColors.emerald400,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTelemetryBlock(
                      'Geotechnical Stations',
                      '30+ Monitored',
                      '● Pan-India Corridors',
                      AppColors.blue400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildTelemetryBlock(
                      'GSI Risk Engine',
                      'Pore-Water API v2.4',
                      '● Neural Model Sync',
                      AppColors.indigo500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTelemetryBlock(
                      'Security Clearance',
                      'NIC Gov Cloud',
                      '● 256-Bit TLS Audited',
                      AppColors.amber400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Citizen Incident Fast-Reporting Bypass Box
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.nerBlue.withValues(alpha: 0.15),
                AppColors.indigo600.withValues(alpha: 0.15),
              ],
            ),
            border: Border.all(color: AppColors.nerBlue.withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.nerBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(LucideIcons.shield_alert, color: AppColors.blue400, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Citizen Fast Field Reporting Bypass',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Witnessing active slope deformation, mud cracks, or highway rockfalls? Citizens do not need officer credentials to broadcast urgent warnings.',
                      style: TextStyle(
                        color: AppColors.slate300,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => ReportModal.show(context),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'Submit Emergency Incident Report',
                              style: TextStyle(
                                color: AppColors.blue400,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(LucideIcons.arrow_right, color: AppColors.blue400, size: 13),
                        ],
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
  }

  Widget _buildTelemetryBlock(
      String title, String mainValue, String statusLine, Color statusColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.slate950.withValues(alpha: 0.7),
        border: Border.all(color: AppColors.slate800),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: AppColors.slate500, fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            mainValue,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            statusLine,
            style: TextStyle(
              color: statusColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Right Column: Authentication Form & Preset Switcher
  Widget _buildRightAuthCard(AuthState authState) {
    final selectedUser = MockData.presetUsers[_selectedPresetKey];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.slate900.withValues(alpha: 0.95),
        border: Border.all(color: AppColors.slate800),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top accent gradient line
          Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.nerBlue, AppColors.indigo600, AppColors.amber400],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppRadius.xl),
                topRight: Radius.circular(AppRadius.xl),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header & Help Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.nerBlue.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(LucideIcons.key_round, color: AppColors.blue400, size: 16),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Officer Authentication Terminal',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Enter your credentials or test with an authorized role',
                                  style: TextStyle(
                                    color: AppColors.slate400,
                                    fontSize: 11,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() => _showHelpModal = true);
                      },
                      icon: const Icon(LucideIcons.circle_question_mark, color: AppColors.slate400, size: 18),
                      tooltip: 'Security clearance assistance',
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Role Preset Quick Switcher
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(LucideIcons.sparkles, color: AppColors.amber400, size: 13),
                        SizedBox(width: 5),
                        Text(
                          'SELECT AUTHORIZED OFFICER ROLE PRESET',
                          style: TextStyle(
                            color: AppColors.slate300,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: AppColors.slate800,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '1-Click Auto-Fill',
                        style: TextStyle(
                          color: AppColors.slate400,
                          fontSize: 9,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // 4 Preset Cards in a grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 2.3,
                  children: MockData.presetUsers.entries.map((entry) {
                    final key = entry.key;
                    final user = entry.value;
                    final isSelected = _selectedPresetKey == key;

                    return InkWell(
                      onTap: () => _handleSelectPreset(key),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.nerBlue.withValues(alpha: 0.15)
                              : AppColors.slate950.withValues(alpha: 0.6),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.nerBlue
                                : AppColors.slate800,
                            width: isSelected ? 1.5 : 1,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                gradient: _getAvatarGradient(key),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                user.avatarInitials,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    user.name.split(' ').take(2).join(' '),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    user.role,
                                    style: const TextStyle(
                                      color: AppColors.slate400,
                                      fontSize: 9,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(LucideIcons.circle_check_big,
                                  color: AppColors.blue400, size: 14),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Selected Profile Badge Bar with Quick Login
                if (selectedUser != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.slate950.withValues(alpha: 0.9),
                      border: Border.all(color: AppColors.slate800),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: _getAvatarGradient(_selectedPresetKey),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            selectedUser.avatarInitials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    selectedUser.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: AppColors.nerBlue.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      selectedUser.badgeId,
                                      style: const TextStyle(
                                        color: AppColors.blue400,
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                selectedUser.organization,
                                style: const TextStyle(
                                  color: AppColors.slate400,
                                  fontSize: 10,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: authState.isLoading
                              ? null
                              : () => _handleQuickLogin(_selectedPresetKey),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.nerBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text('Quick Login'),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 14),

                // Error Banner
                if (authState.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.red500.withValues(alpha: 0.15),
                      border: Border.all(color: AppColors.red500.withValues(alpha: 0.3)),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.triangle_alert, color: AppColors.red500, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            authState.errorMessage!,
                            style: const TextStyle(
                              color: AppColors.red500,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Success Banner
                if (authState.successMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.emerald500.withValues(alpha: 0.15),
                      border: Border.all(color: AppColors.emerald500.withValues(alpha: 0.3)),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.circle_check_big, color: AppColors.emerald400, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            authState.successMessage!,
                            style: const TextStyle(
                              color: AppColors.emerald400,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Credentials Form
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Email or Badge ID Field
                    const Text(
                      'Officer Email Address or GOI Badge ID',
                      style: TextStyle(
                        color: AppColors.slate300,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailOrBadgeController,
                      autofillHints: const [AutofillHints.username, AutofillHints.email],
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.slate950,
                        prefixIcon: const Icon(LucideIcons.mail, color: AppColors.slate500, size: 16),
                        hintText: 'e.g. r.sharma@gsi.gov.in or GSI-GEO-441',
                        hintStyle: const TextStyle(color: AppColors.slate500, fontSize: 11),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.slate800),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.slate800),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.nerBlue),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Password Field
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Disaster Terminal Passcode / Key',
                          style: TextStyle(
                            color: AppColors.slate300,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            setState(() => _showHelpModal = true);
                          },
                          child: const Text(
                            'Forgot Key?',
                            style: TextStyle(
                              color: AppColors.blue400,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordController,
                      autofillHints: const [AutofillHints.password],
                      obscureText: !_showPassword,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.slate950,
                        prefixIcon: const Icon(LucideIcons.lock, color: AppColors.slate500, size: 16),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _showPassword ? LucideIcons.eye_off : LucideIcons.eye,
                            color: AppColors.slate500,
                            size: 16,
                          ),
                          onPressed: () {
                            setState(() => _showPassword = !_showPassword);
                          },
                        ),
                        hintText: '••••••••••••',
                        hintStyle: const TextStyle(color: AppColors.slate500, fontSize: 11),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.slate800),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.slate800),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.nerBlue),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 2FA OTP Toggle
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.slate950.withValues(alpha: 0.7),
                        border: Border.all(color: AppColors.slate800),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(LucideIcons.shield_check, color: AppColors.emerald400, size: 16),
                                  SizedBox(width: 8),
                                  Text(
                                    'Two-Factor Authentication (2FA OTP)',
                                    style: TextStyle(
                                      color: AppColors.slate300,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              Switch(
                                value: _enable2FA,
                                onChanged: (val) {
                                  setState(() => _enable2FA = val);
                                },
                                activeTrackColor: AppColors.nerBlue,
                              ),
                            ],
                          ),

                          if (_enable2FA) ...[
                            const SizedBox(height: 8),
                            const Divider(color: AppColors.slate800, height: 1),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Enter 6-digit Disaster Token:',
                                  style: TextStyle(
                                    color: AppColors.slate400,
                                    fontSize: 10,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: AppColors.emerald500.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Demo OTP: 849201',
                                    style: TextStyle(
                                      color: AppColors.emerald400,
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _otpCodeController,
                              textAlign: TextAlign.center,
                              maxLength: 6,
                              style: const TextStyle(
                                color: AppColors.emerald400,
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                letterSpacing: 4,
                              ),
                              decoration: InputDecoration(
                                counterText: '',
                                filled: true,
                                fillColor: AppColors.slate900,
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                  borderSide: const BorderSide(color: AppColors.slate800),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                  borderSide: const BorderSide(color: AppColors.slate800),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                  borderSide: const BorderSide(color: AppColors.emerald500),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Remember Me Checkbox
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          onChanged: (val) {
                            setState(() => _rememberMe = val ?? true);
                          },
                          activeColor: AppColors.nerBlue,
                        ),
                        const Expanded(
                          child: Text(
                            'Remember credential token on this terminal',
                            style: TextStyle(
                              color: AppColors.slate400,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Primary Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: authState.isLoading ? null : _handleLoginSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.nerBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        child: authState.isLoading
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Authenticating GOI Clearance...',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ],
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(LucideIcons.shield_check, size: 16),
                                  SizedBox(width: 8),
                                  Text(
                                    'Authenticate & Enter Command Center',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(LucideIcons.arrow_right, size: 15),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Divider: National SSO
                    const Row(
                      children: [
                        Expanded(child: Divider(color: AppColors.slate800)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'NATIONAL SINGLE SIGN-ON',
                            style: TextStyle(
                              color: AppColors.slate500,
                              fontWeight: FontWeight.bold,
                              fontSize: 9,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: AppColors.slate800)),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Jan Parichay SSO Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: authState.isLoading ? null : _handleJanParichaySSO,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.slate200,
                          backgroundColor: AppColors.slate950,
                          side: const BorderSide(color: AppColors.slate800),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('🇮🇳', style: TextStyle(fontSize: 13)),
                            SizedBox(width: 8),
                            Text(
                              'Sign in with Jan Parichay / MeriPehchaan (GOI SSO)',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Guest Mode link
                    Center(
                      child: TextButton(
                        onPressed: () => _handleQuickLogin('citizen'),
                        child: const Text(
                          'Enter as Citizen Observer (Guest Mode) →',
                          style: TextStyle(
                            color: AppColors.slate400,
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 5. Help Modal Overlay
  Widget _buildHelpModalOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.8),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(20),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.slate900,
            border: Border.all(color: AppColors.slate800),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        Icon(LucideIcons.circle_question_mark, color: AppColors.blue400, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Officer Access Support & Recovery',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _showHelpModal = false),
                    icon: const Icon(LucideIcons.x, color: AppColors.slate400, size: 16),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Access to BHARAT-LENS is restricted to authorized field scientists, incident commanders, and disaster management executives.',
                style: TextStyle(
                  color: AppColors.slate300,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.slate950,
                  border: Border.all(color: AppColors.slate800),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text('National Emergency Operations:', style: TextStyle(color: AppColors.slate400, fontSize: 11))),
                        SizedBox(width: 8),
                        Text('Toll Free: 1070 / 1078', style: TextStyle(color: AppColors.emerald400, fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 11)),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text('GSI Geohazard Support:', style: TextStyle(color: AppColors.slate400, fontSize: 11))),
                        SizedBox(width: 8),
                        Text('helpdesk@gsi.gov.in', style: TextStyle(color: AppColors.blue400, fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 11)),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text('NIC Disaster SSO Desk:', style: TextStyle(color: AppColors.slate400, fontSize: 11))),
                        SizedBox(width: 8),
                        Text('+91 11 2430 5000', style: TextStyle(color: AppColors.amber400, fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              const Text(
                'Tip for evaluation: Click any of the 4 officer role presets above (Dr. Rajeshwar Sharma, Dr. Sunita Deshmukh, etc.) to immediately test the system with verified credentials.',
                style: TextStyle(
                  color: AppColors.slate400,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => setState(() => _showHelpModal = false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.nerBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: const Text('Understood', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 6. Footer
  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.slate950,
        border: Border(
          top: BorderSide(color: AppColors.slate900, width: 1),
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Smart India Hackathon 2026 Prototype • GSI & NDMA Alignment',
              style: TextStyle(color: AppColors.slate500, fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            children: [
              Text('256-BIT AES ENCRYPTED', style: TextStyle(color: AppColors.slate500, fontSize: 9, fontFamily: 'monospace')),
              SizedBox(width: 8),
              Text('•', style: TextStyle(color: AppColors.slate700, fontSize: 9)),
              SizedBox(width: 8),
              Text('CERT-IN AUDITED', style: TextStyle(color: AppColors.slate500, fontSize: 9, fontFamily: 'monospace')),
              SizedBox(width: 8),
              Text('•', style: TextStyle(color: AppColors.slate700, fontSize: 9)),
              SizedBox(width: 8),
              Text('NIC DISASTER CLOUD', style: TextStyle(color: AppColors.slate500, fontSize: 9, fontFamily: 'monospace')),
            ],
          ),
        ],
      ),
    );
  }
}
