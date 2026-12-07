import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../core/constants.dart';

/// AboutScreen: Architectural overview of the BHARAT-LENS national surveillance platform.
class AboutScreen extends StatelessWidget {
  final bool showAppBar;
  const AboutScreen({super.key, this.showAppBar = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: showAppBar ? _buildAppBar(context) : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header Section
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.nerBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          '🇮🇳 National Disaster Management Initiative • SIH 2026',
                          style: TextStyle(
                            color: AppColors.nerBlue,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'About BHARAT-LENS',
                        style: TextStyle(
                          color: AppColors.slate900,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Pan-India Landslide Early Warning, Geotechnical Susceptibility Prediction & Geospatial Intelligence Architecture',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.slate600,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => context.go('/'),
                            icon: const Icon(LucideIcons.arrow_left, size: 16),
                            label: const Text('Back to Command Center Dashboard'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.nerBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadius.md),
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.go('/risk-map'),
                            icon: const Icon(LucideIcons.map, size: 16),
                            label: const Text('National GIS Map'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.nerBlue,
                              side: const BorderSide(color: AppColors.nerBlue),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadius.md),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Problem & Solution Row
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth >= 680;
                    return Flex(
                      direction: isDesktop ? Axis.horizontal : Axis.vertical,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: isDesktop ? 1 : 0,
                          child: _buildInfoCard(
                            icon: LucideIcons.target,
                            iconColor: AppColors.riskCritical,
                            iconBg: AppColors.riskCritical.withValues(alpha: 0.1),
                            title: 'The Pan-India Hazard Landscape',
                            description:
                                'Over 12.6% of India\'s landmass (approx. 4.2 lakh sq. km) spanning 19 States and Union Territories is chronically prone to landslides. From catastrophic debris flows in Wayanad & Idukki to extreme slope subsidence in Joshimath and Ramban NH-44, vulnerable mountain communities face severe loss of life.',
                          ),
                        ),
                        SizedBox(
                          width: isDesktop ? 16 : 0,
                          height: isDesktop ? 0 : 16,
                        ),
                        Expanded(
                          flex: isDesktop ? 1 : 0,
                          child: _buildInfoCard(
                            icon: LucideIcons.shield,
                            iconColor: AppColors.nerBlue,
                            iconBg: AppColors.nerBlue.withValues(alpha: 0.1),
                            title: 'Our Unified National Solution',
                            description:
                                'BHARAT-LENS unifies satellite feeds, live meteorology, and geotechnical AI to deliver actionable early warnings before disaster strikes across all Indian mountain states.',
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // API Integrations Showcase Card
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.slate950, AppColors.nerNavy, AppColors.slate950],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.slate800),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(LucideIcons.sparkles, color: Color(0xFFFBBF24), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'INTEGRATED API ECOSYSTEM & ENGINES',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'The application seamlessly connects multiple live external cloud services and geospatial APIs configured in the environment:',
                        style: TextStyle(
                          color: AppColors.slate300,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 4 Grid items
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final count = constraints.maxWidth > 800 ? 4 : (constraints.maxWidth > 500 ? 2 : 1);
                          return GridView.count(
                            crossAxisCount: count,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: count == 4 ? 1.05 : 1.4,
                            children: const [
                              _EcosystemCard(
                                icon: LucideIcons.navigation,
                                iconColor: Color(0xFF60A5FA),
                                title: 'Google Maps API',
                                description:
                                    'Provides interactive Pan-India GIS rendering, terrain & hybrid satellite views, coordinate picking, georeferenced hazard markers, and dynamic route monitoring.',
                              ),
                              _EcosystemCard(
                                icon: LucideIcons.cloud_rain,
                                iconColor: Color(0xFF38BDF8),
                                title: 'OpenWeatherMap API',
                                description:
                                    'Supplies real-time meteorological telemetry and live radar precipitation tile overlays.',
                              ),
                              _EcosystemCard(
                                icon: LucideIcons.cpu,
                                iconColor: Color(0xFF34D399),
                                title: 'GSI AI/ML Risk Model',
                                description:
                                    'Calculates dynamic susceptibility using Antecedent Precipitation Index, regolith pore-water saturation, and slope thresholds.',
                              ),
                              _EcosystemCard(
                                icon: LucideIcons.layers,
                                iconColor: Color(0xFFFBBF24),
                                title: 'ISRO Bhuvan & Broadcast',
                                description:
                                    'Integrates multi-layer topographic base tiles, Web Audio emergency sirens, and multi-language field advisories.',
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // System Architecture Section
                const Center(
                  child: Text(
                    'End-to-End System Architecture',
                    style: TextStyle(
                      color: AppColors.slate900,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Architecture Diagram Box
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.slate200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Layer 1: Inputs
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final count = constraints.maxWidth > 700 ? 4 : 2;
                          return GridView.count(
                            crossAxisCount: count,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: count == 4 ? 1.6 : 2.0,
                            children: const [
                              _ArchNode(
                                icon: LucideIcons.cloud_rain,
                                label: 'OpenWeatherMap API',
                                desc: 'Live precipitation & radar',
                              ),
                              _ArchNode(
                                icon: LucideIcons.map,
                                label: 'Google Maps API',
                                desc: 'Hybrid GIS & terrain DEM',
                              ),
                              _ArchNode(
                                icon: LucideIcons.shield,
                                label: 'GSI Historical Data',
                                desc: '4.2L sq. km slide registry',
                              ),
                              _ArchNode(
                                icon: LucideIcons.rss,
                                label: 'Crowdsourced Reports',
                                desc: 'Field officers & mobile GPS',
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      const Icon(LucideIcons.arrow_down, color: AppColors.slate400, size: 20),
                      const SizedBox(height: 14),

                      // Layer 2: Pipeline
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.slate800,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: const Border(
                            bottom: BorderSide(color: AppColors.nerBlue, width: 4),
                          ),
                        ),
                        child: const Text(
                          'Geospatial Data Pipeline & Antecedent Moisture Calculator',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Icon(LucideIcons.arrow_down, color: AppColors.slate400, size: 20),
                      const SizedBox(height: 14),

                      // Layer 3: ML Engine
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.nerBlue, Color(0xFF2563EB)],
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.nerBlue.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: const [
                            Text(
                              'Multi-Variate Heuristic ML Risk Engine',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Rainfall Trigger (35%) + Soil Saturation (25%) + Slope Gradient (20%) + Altitude (10%) + History (10%)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFDBEAFE),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Icon(LucideIcons.arrow_down, color: AppColors.slate400, size: 20),
                      const SizedBox(height: 14),

                      // Layer 4: Outputs
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isRow = constraints.maxWidth > 500;
                          return Flex(
                            direction: isRow ? Axis.horizontal : Axis.vertical,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: isRow ? 240 : double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.slate50,
                                  border: Border.all(color: AppColors.slate200),
                                  borderRadius: BorderRadius.circular(AppRadius.lg),
                                ),
                                child: Column(
                                  children: const [
                                    Icon(LucideIcons.map, color: AppColors.nerBlue, size: 20),
                                    SizedBox(height: 4),
                                    Text(
                                      'Pan-India GIS Command Map',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.slate900,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: isRow ? 16 : 0, height: isRow ? 0 : 12),
                              Container(
                                width: isRow ? 240 : double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.slate50,
                                  border: Border.all(color: AppColors.slate200),
                                  borderRadius: BorderRadius.circular(AppRadius.lg),
                                ),
                                child: Column(
                                  children: const [
                                    Icon(LucideIcons.bell, color: AppColors.riskCritical, size: 20),
                                    SizedBox(height: 4),
                                    Text(
                                      'NDRF & SDRF Broadcast Alerts',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.slate900,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // 4 Mountain Corridors Section
                const Center(
                  child: Text(
                    'National Mountain Corridors Under Active Surveillance',
                    style: TextStyle(
                      color: AppColors.slate900,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final count = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 500 ? 2 : 1);
                    return GridView.count(
                      crossAxisCount: count,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: count == 4 ? 1.25 : 1.7,
                      children: const [
                        _CorridorCard(
                          title: 'Western Himalayas',
                          states: 'Uttarakhand, Himachal, J&K',
                          hotspots: 'Joshimath, Kedarnath, Shimla, Ramban NH-44',
                          borderColor: Color(0xFFFECACA),
                          bgColor: Color(0xFFFEF2F2),
                          textColor: Color(0xFF7F1D1D),
                        ),
                        _CorridorCard(
                          title: 'Western Ghats & Konkan',
                          states: 'Kerala, Maharashtra, Karnataka, TN',
                          hotspots: 'Wayanad, Idukki, Irshalwadi, Kodagu, Ooty',
                          borderColor: Color(0xFFFED7AA),
                          bgColor: Color(0xFFFFF7ED),
                          textColor: Color(0xFF7C2D12),
                        ),
                        _CorridorCard(
                          title: 'North-Eastern Region',
                          states: 'Sikkim, WB, Assam, Meghalaya, Mizoram',
                          hotspots: 'Gangtok, Darjeeling, Aizawl, Shillong, Tupul',
                          borderColor: Color(0xFFFDE68A),
                          bgColor: Color(0xFFFEFCE8),
                          textColor: Color(0xFF713F12),
                        ),
                        _CorridorCard(
                          title: 'Eastern Ghats & Central',
                          states: 'Odisha, Andhra Pradesh',
                          hotspots: 'Koraput, Araku Valley, Ananthagiri Ghat',
                          borderColor: Color(0xFFA7F3D0),
                          bgColor: Color(0xFFECFDF5),
                          textColor: Color(0xFF064E3B),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.slate900,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.slate600,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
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
              child: const Text(
                '🇮🇳 BHARAT-LENS',
                style: TextStyle(
                  color: AppColors.nerBlue,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'System Architecture',
            style: TextStyle(
              color: AppColors.slate900,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _EcosystemCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;

  const _EcosystemCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: iconColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(
                color: AppColors.slate300,
                fontSize: 11,
                height: 1.4,
              ),
              overflow: TextOverflow.fade,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchNode extends StatelessWidget {
  final IconData icon;
  final String label;
  final String desc;

  const _ArchNode({
    required this.icon,
    required this.label,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.nerBlue, size: 18),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.slate900,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.slate400,
              fontSize: 9,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _CorridorCard extends StatelessWidget {
  final String title;
  final String states;
  final String hotspots;
  final Color borderColor;
  final Color bgColor;
  final Color textColor;

  const _CorridorCard({
    required this.title,
    required this.states,
    required this.hotspots,
    required this.borderColor,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            states,
            style: const TextStyle(
              color: AppColors.slate600,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          RichText(
            text: TextSpan(
              style: const TextStyle(color: AppColors.slate500, fontSize: 10),
              children: [
                const TextSpan(
                  text: 'Monitored: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: hotspots),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
