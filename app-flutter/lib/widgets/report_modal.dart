import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';

/// Modal dialog for submitting new field landslide and rockfall reports.
/// Matches functionality and styling of frontend/src/components/ReportModal.tsx
class ReportModal extends ConsumerStatefulWidget {
  final VoidCallback? onClose;

  const ReportModal({super.key, this.onClose});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => const Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(16),
        child: ReportModal(),
      ),
    );
  }

  @override
  ConsumerState<ReportModal> createState() => _ReportModalState();
}

class _ReportModalState extends ConsumerState<ReportModal> {
  final _formKey = GlobalKey<FormState>();

  String _type = 'Landslide';
  String _severity = 'High';
  RegionZone _region = RegionZone.westernHimalayas;
  late TextEditingController _stateController;
  late TextEditingController _locationController;
  late TextEditingController _coordinatesController;
  late TextEditingController _descriptionController;

  bool _isSubmitting = false;
  bool _submitted = false;
  bool _isGeolocating = false;

  @override
  void initState() {
    super.initState();
    _stateController = TextEditingController(text: 'Uttarakhand');
    _locationController = TextEditingController();
    _coordinatesController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _stateController.dispose();
    _locationController.dispose();
    _coordinatesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleDetectGps() {
    setState(() => _isGeolocating = true);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _isGeolocating = false;
        _coordinatesController.text = '30.5526, 79.5630';
        _stateController.text = 'Uttarakhand';
        if (_locationController.text.isEmpty) {
          _locationController.text = 'Joshimath, Uttarakhand';
        }
      });
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final authState = ref.read(authProvider);
    final user = authState.currentUser;
    final reporterName = user != null
        ? '${user.name} (${user.role} • ${user.badgeId})'
        : 'Citizen Volunteer / Field Unit';

    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    await ref.read(reportsProvider.notifier).addReport(
          type: _type,
          location: _locationController.text.trim(),
          stateName: _stateController.text.trim(),
          region: _region,
          severity: _severity,
          reportedBy: reporterName,
          coordinates: _coordinatesController.text.trim().isNotEmpty
              ? _coordinatesController.text.trim()
              : 'Auto-tagged via GIS',
        );

    setState(() {
      _isSubmitting = false;
      _submitted = true;
    });

    await Future.delayed(const Duration(milliseconds: 1600));

    if (mounted) {
      ref.read(appSettingsProvider.notifier).toggleReportModal(false);
      if (widget.onClose != null) {
        widget.onClose!();
      } else {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
    }
  }

  void _handleClose() {
    ref.read(appSettingsProvider.notifier).toggleReportModal(false);
    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      Navigator.of(context, rootNavigator: true).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportsState = ref.watch(reportsProvider);

    return Container(
      constraints: const BoxConstraints(maxWidth: 520, maxHeight: 720),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.nerBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'NATIONAL INCIDENT TELEMETRY',
                          style: TextStyle(
                            color: AppColors.nerBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Submit Field Landslide Report',
                        style: TextStyle(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _handleClose,
                  icon: const Icon(LucideIcons.x,
                      color: AppColors.slate400, size: 20),
                  tooltip: 'Close report modal',
                ),
              ],
            ),
          ),

          // Body
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _submitted
                  ? _buildSuccessView(reportsState.isOffline)
                  : _buildFormView(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(bool isOffline) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.emerald400.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.circle_check_big,
                color: AppColors.emerald500, size: 30),
          ),
          const SizedBox(height: 16),
          const Text(
            'Incident Report Successfully Logged',
            style: TextStyle(
              color: AppColors.slate900,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Transmitted to National Disaster Management Authority (NDMA) & state SDRF headquarters.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.slate500,
              fontSize: 12,
            ),
          ),
          if (isOffline) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.amber500.withValues(alpha: 0.1),
                border: Border.all(
                    color: AppColors.amber500.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Text(
                'Offline Buffer: Stored locally in device cache. Will auto-sync when network connectivity resumes.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.amber500,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Type & Severity Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hazard Event Type',
                      style: TextStyle(
                        color: AppColors.slate700,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      initialValue: _type,
                      isExpanded: true,
                      decoration: _inputDecoration(),
                      items: const [
                        DropdownMenuItem(
                            value: 'Landslide', child: Text('Landslide')),
                        DropdownMenuItem(
                            value: 'Road Blockage',
                            child: Text('Road Blockage')),
                        DropdownMenuItem(
                            value: 'Slope Crack', child: Text('Slope Crack')),
                        DropdownMenuItem(
                            value: 'Rockfall', child: Text('Rockfall')),
                        DropdownMenuItem(
                            value: 'Slope Movement',
                            child: Text('Slope Movement')),
                        DropdownMenuItem(value: 'Flood', child: Text('Flood')),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _type = val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Severity Level',
                      style: TextStyle(
                        color: AppColors.slate700,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      initialValue: _severity,
                      isExpanded: true,
                      decoration: _inputDecoration(),
                      items: const [
                        DropdownMenuItem(
                            value: 'Critical',
                            child: Text('Critical (Immediate Danger)')),
                        DropdownMenuItem(
                            value: 'High',
                            child: Text('High (Road Blocked)')),
                        DropdownMenuItem(
                            value: 'Medium',
                            child: Text('Medium (Active Movement)')),
                        DropdownMenuItem(
                            value: 'Low',
                            child: Text('Low (Fissure / Crack)')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _severity = val);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Region & State Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Geographic Region',
                      style: TextStyle(
                        color: AppColors.slate700,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<RegionZone>(
                      initialValue: _region,
                      isExpanded: true,
                      decoration: _inputDecoration(),
                      items: const [
                        DropdownMenuItem(
                          value: RegionZone.westernHimalayas,
                          child: Text('Western Himalayas'),
                        ),
                        DropdownMenuItem(
                          value: RegionZone.westernGhats,
                          child: Text('Western Ghats'),
                        ),
                        DropdownMenuItem(
                          value: RegionZone.northEast,
                          child: Text('North-Eastern Region'),
                        ),
                        DropdownMenuItem(
                          value: RegionZone.easternGhats,
                          child: Text('Eastern Ghats'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _region = val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'State / UT',
                      style: TextStyle(
                        color: AppColors.slate700,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      key: const Key('report_state_input'),
                      controller: _stateController,
                      style: const TextStyle(fontSize: 12),
                      decoration: _inputDecoration(
                        hintText: 'e.g. Uttarakhand, Kerala, Himachal',
                        prefixIcon: const Icon(LucideIcons.map,
                            color: AppColors.slate400, size: 16),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Enter State'
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Location Name
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Location / Corridor Name',
                style: TextStyle(
                  color: AppColors.slate700,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              TextFormField(
                key: const Key('report_location_input'),
                controller: _locationController,
                style: const TextStyle(fontSize: 12),
                decoration: _inputDecoration(
                  hintText: 'e.g. Meppadi-Chooralmala Ghat or NH-44 Panthyal',
                  prefixIcon: const Icon(LucideIcons.map_pin,
                      color: AppColors.slate400, size: 16),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Please specify the hazard location'
                    : null,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Coordinates & Auto-locate
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'GPS Coordinates (Latitude, Longitude)',
                      style: TextStyle(
                        color: AppColors.slate700,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _isGeolocating ? null : _handleDetectGps,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.compass,
                            color: AppColors.nerBlue, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          _isGeolocating ? 'Locating...' : 'Auto-Detect My GPS',
                          style: const TextStyle(
                            color: AppColors.nerBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _coordinatesController,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                decoration: _inputDecoration(hintText: 'e.g. 11.5543, 76.1340'),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Field Observations
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Field Observations (Optional)',
                style: TextStyle(
                  color: AppColors.slate700,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                style: const TextStyle(fontSize: 12),
                decoration: _inputDecoration(
                  hintText:
                      'Observed debris volume, road cracks, stranded vehicles...',
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Photo Upload Mockup
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.slate300,
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(AppRadius.md),
              color: AppColors.slate50,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.upload, color: AppColors.nerBlue, size: 18),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Attach slope photo (EXIF GPS auto-extracted)',
                    style: TextStyle(
                      color: AppColors.slate500,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Submit button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.nerNavy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: _isSubmitting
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
                        Flexible(
                          child: Text(
                            'Transmitting Incident Report...',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.send, size: 15),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Submit Incident Report to Central Command',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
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

  InputDecoration _inputDecoration({String? hintText, Widget? prefixIcon}) {
    return InputDecoration(
      isDense: true,
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.slate400, fontSize: 11),
      prefixIcon: prefixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.slate300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.slate300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.nerBlue),
      ),
    );
  }
}
