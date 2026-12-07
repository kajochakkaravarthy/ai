import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

/// ReportsScreen: Crowdsourced & Tactical Field Incident Verification Portal.
/// Replicates frontend/src/pages/Reports.tsx with high visual fidelity.
class ReportsScreen extends ConsumerStatefulWidget {
  final bool showAppBar;
  const ReportsScreen({super.key, this.showAppBar = false});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  final List<String> _filterPills = [
    'All',
    'Landslide',
    'Road Blockage',
    'Slope Crack',
    'Rockfall',
    'Flood',
    'Critical',
  ];

  final List<String> _regions = [
    'All India',
    'Western Himalayas',
    'Western Ghats',
    'North-East',
  ];

  bool _isBriefModalOpen = false;
  String _briefGeneratedTime = '';

  void _handleExportCsv() {
    final csvData = ref.read(reportsProvider.notifier).generateCsv();
    Clipboard.setData(ClipboardData(text: csvData));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(LucideIcons.circle_check_big, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Incident Records CSV copied to clipboard and ready for export!',
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.emerald500,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _openBriefModal() {
    setState(() {
      _briefGeneratedTime =
          DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
      _isBriefModalOpen = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reportsState = ref.watch(reportsProvider);
    final filteredReports = reportsState.filteredReports;

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: widget.showAppBar ? _buildAppBar() : null,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    _buildHeader(),

                    const SizedBox(height: 20),

                    // Table Card
                    _buildTableCard(reportsState, filteredReports),
                  ],
                ),
              ),
            ),
          ),

          // NDMA Situation Brief Modal Overlay
          if (_isBriefModalOpen) _buildBriefModalOverlay(reportsState),
        ],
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
              'Field Incident Reports',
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
          onPressed: () => context.go('/login'),
          icon: const Icon(LucideIcons.shield_check, size: 16),
          label: const Text('Portal'),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 720;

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
                'CROWDSOURCED & TACTICAL VERIFICATION',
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
                Icon(LucideIcons.clipboard_list,
                    color: AppColors.nerBlue, size: 26),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Pan-India Field Incident Reports',
                    style: TextStyle(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      letterSpacing: -0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Geotagged slope movement, road cuts, and debris avalanches submitted by field officers & citizens.',
              style: TextStyle(color: AppColors.slate500, fontSize: 13),
            ),
          ],
        );

        final actionButtons = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // Export CSV button
            OutlinedButton.icon(
              onPressed: _handleExportCsv,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.slate700,
                side: const BorderSide(color: AppColors.slate300),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(LucideIcons.download, size: 14),
              label: const Text(
                'Export Reports (CSV)',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),

            // Generate NDMA Situation Brief button
            ElevatedButton.icon(
              onPressed: _openBriefModal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald500,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(LucideIcons.file_text, size: 14),
              label: const Text(
                'Generate NDMA Brief',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),

            // File New Report button
            ElevatedButton.icon(
              onPressed: () => ReportModal.show(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.nerBlue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(LucideIcons.plus, size: 15),
              label: const Text(
                'File New Field Report',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        );

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: 16),
              actionButtons,
            ],
          );
        } else {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: 16),
              actionButtons,
            ],
          );
        }
      },
    );
  }

  Widget _buildTableCard(
      ReportsState state, List<FieldReport> filteredReports) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Filter Bar
          _buildFilterBar(state),

          // Table
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 900),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(Colors.white),
                dataRowMinHeight: 58,
                dataRowMaxHeight: 68,
                horizontalMargin: 20,
                columnSpacing: 24,
                columns: const [
                  DataColumn(
                    label: Text(
                      'REPORT ID',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'LOCATION & SECTOR',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'REGION & STATE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'HAZARD TYPE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'SEVERITY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'REPORTER',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'TIME',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'NDRF STATUS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
                rows: filteredReports.map((report) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          report.id,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            color: AppColors.nerBlue,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              report.location,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate900,
                                fontSize: 12,
                              ),
                            ),
                            if (report.coordinates != null)
                              Text(
                                'GPS: ${report.coordinates}',
                                style: const TextStyle(
                                  color: AppColors.slate400,
                                  fontFamily: 'monospace',
                                  fontSize: 10,
                                ),
                              ),
                          ],
                        ),
                      ),
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              report.region.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: AppColors.slate700,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              report.state,
                              style: const TextStyle(
                                color: AppColors.slate400,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Text(
                          report.type,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      DataCell(_buildSeverityPill(report.severity)),
                      DataCell(
                        Text(
                          report.reportedBy,
                          style: const TextStyle(
                            color: AppColors.slate600,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          report.time,
                          style: const TextStyle(
                            color: AppColors.slate400,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      DataCell(_buildStatusPill(report.status)),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),

          if (filteredReports.isEmpty)
            Padding(
              padding: const EdgeInsets.all(48.0),
              child: Column(
                children: [
                  Icon(LucideIcons.clipboard_list,
                      color: AppColors.slate300, size: 40),
                  const SizedBox(height: 12),
                  const Text(
                    'No field reports match the chosen filter.',
                    style: TextStyle(
                      color: AppColors.slate400,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(ReportsState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.slate50,
        border: Border(bottom: BorderSide(color: AppColors.slate200, width: 1)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 680;

          final pillsWidget = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.list_filter,
                  color: AppColors.slate400, size: 15),
              const SizedBox(width: 8),
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filterPills.map((filter) {
                      final isSelected = state.filterType == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () {
                            ref
                                .read(reportsProvider.notifier)
                                .setFilterType(filter);
                          },
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.nerNavy
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.nerNavy
                                    : AppColors.slate200,
                              ),
                            ),
                            child: Text(
                              filter,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.slate600,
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
              ),
            ],
          );

          final regionDropdown = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Region:',
                style: TextStyle(
                  color: AppColors.slate400,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: state.filterRegion,
                    isDense: true,
                    style: const TextStyle(
                      color: AppColors.slate700,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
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
                        ref
                            .read(reportsProvider.notifier)
                            .setFilterRegion(val);
                      }
                    },
                  ),
                ),
              ),
            ],
          );

          if (isMobile) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                pillsWidget,
                const SizedBox(height: 10),
                regionDropdown,
              ],
            );
          } else {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: pillsWidget),
                const SizedBox(width: 12),
                regionDropdown,
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildSeverityPill(String severity) {
    Color bg;
    Color fg;

    switch (severity.toLowerCase()) {
      case 'critical':
        bg = const Color(0xFFFEE2E2);
        fg = AppColors.red700;
        break;
      case 'high':
        bg = const Color(0xFFFFEDD5);
        fg = const Color(0xFFC2410C);
        break;
      case 'medium':
        bg = const Color(0xFFFEF9C3);
        fg = const Color(0xFFA16207);
        break;
      default:
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF15803D);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        severity.toUpperCase(),
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w900,
          fontSize: 10,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    final isVerified = status == 'Verified';
    final dotColor = isVerified ? AppColors.emerald500 : AppColors.amber500;
    final pillBg = isVerified
        ? AppColors.emerald400.withValues(alpha: 0.1)
        : AppColors.amber400.withValues(alpha: 0.1);
    final borderCol = isVerified
        ? AppColors.emerald400.withValues(alpha: 0.3)
        : AppColors.amber400.withValues(alpha: 0.3);
    final textColor = isVerified ? const Color(0xFF047857) : const Color(0xFFB45309);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: pillBg,
        border: Border.all(color: borderCol),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            isVerified ? 'Verified' : 'Pending Review',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // NDMA Situation Brief Modal
  Widget _buildBriefModalOverlay(ReportsState state) {
    final filtered = state.filteredReports;
    final criticalReports =
        filtered.where((r) => r.severity == 'Critical').take(4).toList();

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 640, maxHeight: 720),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: const BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppRadius.xl),
                    topRight: Radius.circular(AppRadius.xl),
                  ),
                  border: Border(
                    bottom: BorderSide(color: AppColors.slate200, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.nerNavy,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            alignment: Alignment.center,
                            child: const Text('🇮🇳',
                                style: TextStyle(fontSize: 14)),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'National Disaster Management Authority (NDMA)',
                                  style: TextStyle(
                                    color: AppColors.slate900,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Situation Assessment Brief • GSI Integrated Command',
                                  style: TextStyle(
                                    color: AppColors.slate500,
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
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('NDMA Brief ready for printing.'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.nerBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                          ),
                          icon: const Icon(LucideIcons.printer, size: 13),
                          label: const Text(
                            'Print / Save PDF',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Close brief modal',
                          onPressed: () =>
                              setState(() => _isBriefModalOpen = false),
                          icon: const Icon(LucideIcons.x,
                              color: AppColors.slate400, size: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Alert Banner
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          border: Border.all(color: const Color(0xFFFECACA)),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(LucideIcons.shield_alert,
                                    color: AppColors.red700, size: 16),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'OPERATIONAL SITUATION REPORT: LEVEL-3 HAZARD ADVISORY',
                                    style: TextStyle(
                                      color: AppColors.red700,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Generated at $_briefGeneratedTime across ${state.filterRegion}. Field teams and SDRF battalions are alerted along primary national highway corridors.',
                              style: const TextStyle(
                                color: Color(0xFF991B1B),
                                fontSize: 11,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Statistics Overview Grid
                      Row(
                        children: [
                          Expanded(
                            child: _buildBriefStatCard(
                              title: 'TOTAL FILTERED REPORTS',
                              value: '${filtered.length}',
                              valueColor: AppColors.slate900,
                              bgColor: AppColors.slate50,
                              borderColor: AppColors.slate200,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildBriefStatCard(
                              title: 'CRITICAL INCIDENTS',
                              value: '${state.criticalCount}',
                              valueColor: AppColors.red700,
                              bgColor: const Color(0xFFFEF2F2),
                              borderColor: const Color(0xFFFECACA),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildBriefStatCard(
                              title: 'NDRF VERIFIED',
                              value: '${state.verifiedCount}',
                              subText: '(${state.pendingCount} pending)',
                              valueColor: AppColors.emerald500,
                              bgColor: const Color(0xFFF0FDF4),
                              borderColor: const Color(0xFFBBF7D0),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // High Priority Critical Items
                      const Text(
                        'ACTIVE CRITICAL FIELD INTERVENTIONS:',
                        style: TextStyle(
                          color: AppColors.slate500,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),

                      if (criticalReports.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.slate200),
                          ),
                          child: const Text(
                            'No critical incidents actively reported in selected sector.',
                            style: TextStyle(
                                color: AppColors.slate500, fontSize: 12),
                          ),
                        )
                      else
                        Column(
                          children: criticalReports.map((report) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.slate50,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                border: Border.all(color: AppColors.slate200),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${report.location} (${report.state})',
                                          style: const TextStyle(
                                            color: AppColors.slate900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'ID: ${report.id} • Type: ${report.type} • Time: ${report.time}',
                                          style: const TextStyle(
                                            color: AppColors.slate500,
                                            fontFamily: 'monospace',
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEE2E2),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'CRITICAL',
                                      style: TextStyle(
                                        color: AppColors.red700,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),

                      const SizedBox(height: 18),

                      // Authority Notice Footer
                      const Divider(color: AppColors.slate200, height: 1),
                      const SizedBox(height: 12),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Verified by GSI Geospatial Risk Control Center • New Delhi',
                              style: TextStyle(
                                color: AppColors.slate400,
                                fontSize: 10,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            'DOC-REF: NDMA-BL-2026',
                            style: TextStyle(
                              color: AppColors.slate500,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBriefStatCard({
    required String title,
    required String value,
    String? subText,
    required Color valueColor,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.slate400,
              fontWeight: FontWeight.bold,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              if (subText != null) ...[
                const SizedBox(width: 4),
                Text(
                  subText,
                  style: const TextStyle(
                    color: AppColors.slate500,
                    fontSize: 10,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
