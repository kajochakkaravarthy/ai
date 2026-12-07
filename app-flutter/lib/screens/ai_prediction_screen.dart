import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/report_modal.dart';

/// Pan-India AI Landslide Risk Prediction Lab Screen.
/// Ingests real-time OpenWeatherMap atmospheric parameters, slope angle,
/// altitude, and historical events to compute slope failure susceptibility.
/// Matches frontend/src/pages/AiPrediction.tsx.
class AiPredictionScreen extends ConsumerStatefulWidget {
  final bool showAppBar;
  const AiPredictionScreen({super.key, this.showAppBar = false});

  @override
  ConsumerState<AiPredictionScreen> createState() => _AiPredictionScreenState();
}

class _AiPredictionScreenState extends ConsumerState<AiPredictionScreen> {
  late TextEditingController _locationController;
  late TextEditingController _rainfallController;
  late TextEditingController _forecastController;
  late TextEditingController _soilMoistureController;
  late TextEditingController _slopeController;
  late TextEditingController _elevationController;
  late TextEditingController _historyController;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final formData = ref.read(predictionProvider).formData;
    _locationController = TextEditingController(text: formData.location);
    _rainfallController =
        TextEditingController(text: formData.rainfall.round().toString());
    _forecastController =
        TextEditingController(text: formData.forecast.round().toString());
    _soilMoistureController =
        TextEditingController(text: formData.soilMoisture.round().toString());
    _slopeController =
        TextEditingController(text: formData.slope.round().toString());
    _elevationController =
        TextEditingController(text: formData.elevation.round().toString());
    _historyController =
        TextEditingController(text: formData.history.toString());
  }

  @override
  void dispose() {
    _locationController.dispose();
    _rainfallController.dispose();
    _forecastController.dispose();
    _soilMoistureController.dispose();
    _slopeController.dispose();
    _elevationController.dispose();
    _historyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _syncControllersWithState(PredictionFormValues data) {
    if (_locationController.text != data.location) {
      _locationController.text = data.location;
    }
    if (_rainfallController.text != data.rainfall.round().toString()) {
      _rainfallController.text = data.rainfall.round().toString();
    }
    if (_forecastController.text != data.forecast.round().toString()) {
      _forecastController.text = data.forecast.round().toString();
    }
    if (_soilMoistureController.text != data.soilMoisture.round().toString()) {
      _soilMoistureController.text = data.soilMoisture.round().toString();
    }
    if (_slopeController.text != data.slope.round().toString()) {
      _slopeController.text = data.slope.round().toString();
    }
    if (_elevationController.text != data.elevation.round().toString()) {
      _elevationController.text = data.elevation.round().toString();
    }
    if (_historyController.text != data.history.toString()) {
      _historyController.text = data.history.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(predictionProvider);
    final notifier = ref.read(predictionProvider.notifier);

    // Sync input fields when preset or saved assessment is loaded
    ref.listen(predictionProvider, (prev, next) {
      if (prev?.formData != next.formData) {
        _syncControllersWithState(next.formData);
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // slate-50
      appBar: widget.showAppBar ? _buildAppBar() : null,
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1150),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderBanner(),
                const SizedBox(height: 20),
                _buildPresetsBar(state, notifier),
                const SizedBox(height: 24),
                _buildMainGrid(state, notifier),
                const SizedBox(height: 32),
                _buildSavedAssessmentsHistory(state, notifier),
                const SizedBox(height: 32),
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
              'AI Hazard Lab',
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

  Widget _buildHeaderBanner() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.nerBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'NEURAL RISK INFERENCE ENGINE',
                style: TextStyle(
                  color: AppColors.nerBlue,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const Text(
              'Trained on Geological Survey of India (GSI) & IMD Threshold Curves',
              style: TextStyle(
                color: AppColors.slate500,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Row(
          children: [
            Icon(LucideIcons.brain_circuit, color: AppColors.nerBlue, size: 28),
            SizedBox(width: 10),
            Flexible(
              child: Text(
                'Pan-India AI Landslide Risk Prediction',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.slate900,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Ingest real-time OpenWeatherMap atmospheric parameters, slope angle, altitude, and historical events to compute slope failure susceptibility anywhere in India.',
          style: TextStyle(
            color: AppColors.slate500,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildPresetsBar(PredictionState state, PredictionNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.sparkles, color: AppColors.amber500, size: 16),
              SizedBox(width: 6),
              Text(
                'QUICK-SELECT HIGH HAZARD HOTSPOTS ACROSS INDIA:',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate500,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kPanIndiaPresets.map((preset) {
              final isSelected = state.formData.location == preset.name;
              final cityName = preset.name.split(',')[0].trim();
              final regionCode = preset.region.split(' ')[0].trim();

              return InkWell(
                onTap: () {
                  notifier.selectPreset(preset);
                },
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.slate900 : AppColors.slate50,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color:
                          isSelected ? AppColors.slate900 : AppColors.slate200,
                    ),
                    boxShadow: isSelected
                        ? const [
                            BoxShadow(
                              color: Color(0x1F000000),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        cityName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.slate700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '($regionCode)',
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected
                              ? const Color(0xFF94A3B8)
                              : AppColors.slate400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMainGrid(PredictionState state, PredictionNotifier notifier) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildInputFormCard(state, notifier),
              const SizedBox(height: 24),
              _buildInferenceResultsCard(state, notifier),
            ],
          );
        } else {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildInputFormCard(state, notifier)),
              const SizedBox(width: 24),
              Expanded(child: _buildInferenceResultsCard(state, notifier)),
            ],
          );
        }
      },
    );
  }

  Widget _buildInputFormCard(
      PredictionState state, PredictionNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Environmental & Geotechnical Inputs',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Step 1 of 2',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Location & Live Weather Fetch
          const Text(
            'Indian District / Hill Station Name',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.slate700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _locationController,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate800,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(LucideIcons.map_pin,
                        size: 16, color: AppColors.slate400),
                    hintText: 'e.g. Wayanad, Joshimath, Munnar...',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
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
                      borderSide: const BorderSide(
                          color: AppColors.nerBlue, width: 1.5),
                    ),
                  ),
                  onChanged: (val) {
                    notifier.updateLocation(val);
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: state.isFetchingWeather
                    ? null
                    : () {
                        final loc = _locationController.text.trim();
                        if (loc.isNotEmpty) {
                          notifier.triggerLiveWeather(loc);
                        }
                      },
                icon: state.isFetchingWeather
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(LucideIcons.cloud_lightning, size: 14),
                label: Text(
                  state.isFetchingWeather ? 'Fetching...' : 'Fetch Live OWM',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB), // blue-600
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ],
          ),

          if (state.weatherNotice != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF), // blue-50
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: const Color(0xFFBFDBFE)), // blue-200
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    LucideIcons.circle_check_big,
                    size: 15,
                    color: Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.weatherNotice!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF1E40AF), // blue-800
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Weather Inputs
          Row(
            children: [
              Expanded(
                child: _buildParameterField(
                  label: 'Observed 24h Rain (mm)',
                  controller: _rainfallController,
                  min: 0,
                  max: 1000,
                  currentVal: state.formData.rainfall,
                  unit: 'mm',
                  onChanged: (val) => notifier.updateRainfall(val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildParameterField(
                  label: 'Forecast Rain (24h mm)',
                  controller: _forecastController,
                  min: 0,
                  max: 500,
                  currentVal: state.formData.forecast,
                  unit: 'mm',
                  onChanged: (val) => notifier.updateForecast(val),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Soil Moisture & Slope
          Row(
            children: [
              Expanded(
                child: _buildParameterField(
                  label: 'Soil Saturation (%)',
                  controller: _soilMoistureController,
                  min: 0,
                  max: 100,
                  currentVal: state.formData.soilMoisture,
                  unit: '%',
                  onChanged: (val) => notifier.updateSoilMoisture(val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildParameterField(
                  label: 'Slope Gradient (degrees)',
                  controller: _slopeController,
                  min: 0,
                  max: 80,
                  currentVal: state.formData.slope,
                  unit: '°',
                  onChanged: (val) => notifier.updateSlope(val),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Elevation & Historical Slide Events
          Row(
            children: [
              Expanded(
                child: _buildParameterField(
                  label: 'Elevation (m MSL)',
                  controller: _elevationController,
                  min: 0,
                  max: 7000,
                  currentVal: state.formData.elevation,
                  unit: 'm',
                  onChanged: (val) => notifier.updateElevation(val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildParameterField(
                  label: 'Historical Slide Events',
                  controller: _historyController,
                  min: 0,
                  max: 100,
                  currentVal: state.formData.history.toDouble(),
                  unit: 'events',
                  onChanged: (val) => notifier.updateHistory(val.round()),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Predict Button
          ElevatedButton(
            onPressed: (state.isPredicting || state.formData.location.isEmpty)
                ? null
                : () {
                    notifier.executePrediction();
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.nerNavy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: state.isPredicting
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
                      SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'Running Geotechnical ML Model...',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.calculator, size: 16),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Execute Landslide Vulnerability Analysis',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildParameterField({
    required String label,
    required TextEditingController controller,
    required double min,
    required double max,
    required double currentVal,
    required String unit,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.slate700,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.slate800,
          ),
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            suffixText: unit,
            suffixStyle: const TextStyle(
              fontSize: 11,
              color: AppColors.slate400,
            ),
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
              borderSide:
                  const BorderSide(color: AppColors.nerBlue, width: 1.5),
            ),
          ),
          onChanged: (text) {
            final parsed = double.tryParse(text);
            if (parsed != null) {
              final clamped = parsed.clamp(min, max);
              onChanged(clamped);
            }
          },
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            activeTrackColor: AppColors.nerBlue,
            inactiveTrackColor: AppColors.slate200,
            thumbColor: AppColors.nerBlue,
          ),
          child: Slider(
            value: currentVal.clamp(min, max),
            min: min,
            max: max,
            onChanged: (newVal) {
              controller.text = newVal.round().toString();
              onChanged(newVal);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInferenceResultsCard(
      PredictionState state, PredictionNotifier notifier) {
    return Container(
      constraints: const BoxConstraints(minHeight: 480),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (state.prediction == null && !state.isPredicting)
            _buildReadyStatePlaceholder(),
          if (state.isPredicting) _buildPredictingState(),
          if (state.prediction != null && !state.isPredicting)
            _buildPredictionDetails(state, notifier),
        ],
      ),
    );
  }

  Widget _buildReadyStatePlaceholder() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.slate200),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              LucideIcons.activity,
              size: 40,
              color: AppColors.nerBlue,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Inference Engine Ready',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.slate800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose any Indian hill station preset above, or enter coordinates/district name to ingest real-time weather from OpenWeatherMap and trigger model prediction.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.slate500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictingState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  backgroundColor: AppColors.slate200,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.nerBlue),
                ),
              ),
              const Icon(
                LucideIcons.brain_circuit,
                size: 36,
                color: AppColors.nerBlue,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Computing Factor Susceptibility...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Cross-referencing soil pore pressure & rainfall thresholds',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.slate500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionDetails(
      PredictionState state, PredictionNotifier notifier) {
    final pred = state.prediction!;

    Color headerColor;
    switch (pred.level) {
      case RiskLevel.critical:
        headerColor = const Color(0xFFDC2626); // red-600
        break;
      case RiskLevel.high:
        headerColor = const Color(0xFFF97316); // orange-500
        break;
      case RiskLevel.moderate:
        headerColor = const Color(0xFFEAB308); // yellow-500
        break;
      case RiskLevel.low:
        headerColor = const Color(0xFF16A34A); // green-600
        break;
    }

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Score Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            color: headerColor,
            child: Column(
              children: [
                Text(
                  'PREDICTED LANDSLIDE PROBABILITY • ${state.formData.location}'
                      .toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${pred.score}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 44,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${pred.level.label.toUpperCase()} RISK LEVEL',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Factor Breakdown
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'CONTRIBUTING GEOTECHNICAL FACTORS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate400,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 14),

                ...pred.factors.map((factor) {
                  Color factorColor = AppColors.nerBlue;
                  if (factor.contribution > 80) {
                    factorColor = const Color(0xFFDC2626); // red-600
                  } else if (factor.contribution > 50) {
                    factorColor = const Color(0xFFF97316); // orange-500
                  }

                  Color impactColor = AppColors.slate600;
                  FontWeight impactWeight = FontWeight.w600;
                  if (factor.impact == 'Critical Impact') {
                    impactColor = const Color(0xFFDC2626);
                    impactWeight = FontWeight.w800;
                  } else if (factor.impact == 'High Impact') {
                    impactColor = const Color(0xFFF97316);
                    impactWeight = FontWeight.w800;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                factor.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slate800,
                                ),
                              ),
                            ),
                            Text(
                              factor.impact,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: impactWeight,
                                color: impactColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (factor.contribution / 100.0).clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: AppColors.slate100,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(factorColor),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          factor.details,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.slate500,
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                // Advisory Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(LucideIcons.shield_alert,
                              size: 15, color: AppColors.nerBlue),
                          SizedBox(width: 6),
                          Text(
                            'NDMA Emergency Advisory:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.slate800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        pred.advisory,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.slate600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: state.isSaved
                            ? null
                            : () {
                                notifier.saveAssessment();
                              },
                        icon: Icon(
                          state.isSaved
                              ? LucideIcons.bookmark_check
                              : LucideIcons.bookmark_plus,
                          size: 14,
                        ),
                        label: Text(
                          state.isSaved
                              ? 'Saved to History ✓'
                              : 'Save Assessment',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: state.isSaved
                              ? const Color(0xFF047857) // emerald-700
                              : AppColors.nerBlue,
                          backgroundColor: state.isSaved
                              ? const Color(0xFFECFDF5) // emerald-50
                              : const Color(0xFFEFF6FF), // blue-50
                          side: BorderSide(
                            color: state.isSaved
                                ? const Color(0xFF6EE7B7) // emerald-300
                                : const Color(0xFFBFDBFE), // blue-200
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        _showPrintModal(context, state);
                      },
                      icon: const Icon(LucideIcons.download, size: 14),
                      label: const Text(
                        'Export Brief',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.slate700,
                        backgroundColor: AppColors.slate100,
                        side: const BorderSide(color: AppColors.slate200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                ElevatedButton.icon(
                  onPressed: () {
                    ReportModal.show(context);
                  },
                  icon: const Icon(LucideIcons.shield_alert,
                      size: 14, color: Color(0xFFF87171)), // red-400
                  label: const Text(
                    'File Rapid Incident Report',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.nerNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedAssessmentsHistory(
      PredictionState state, PredictionNotifier notifier) {
    return Container(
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
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Table Card Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            color: AppColors.slate50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(LucideIcons.bookmark_plus,
                        size: 16, color: AppColors.nerBlue),
                    SizedBox(width: 8),
                    Text(
                      'Saved Hazard Assessments History',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slate900,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${state.savedPredictions.length} Records In Local Database',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate400,
                  ),
                ),
              ],
            ),
          ),

          if (state.savedPredictions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'No saved assessments yet. Run an analysis above and click "Save Assessment to History".',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.slate400,
                  ),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 750) {
                  return _buildSavedCardsMobile(state, notifier);
                } else {
                  return _buildSavedTableDesktop(state, notifier);
                }
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSavedTableDesktop(
      PredictionState state, PredictionNotifier notifier) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 800),
        child: DataTable(
          headingRowHeight: 40,
          dataRowMinHeight: 52,
          dataRowMaxHeight: 58,
          horizontalMargin: 18,
          columnSpacing: 20,
          headingRowColor: WidgetStateProperty.all(Colors.white),
          columns: const [
            DataColumn(
              label: Text(
                'ID & TIMESTAMP',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate400,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'LOCATION',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate400,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'RAINFALL',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate400,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'MOISTURE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate400,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'SLOPE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate400,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'RISK SCORE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate400,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'ACTIONS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate400,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
          rows: state.savedPredictions.map((sp) {
            Color badgeBg;
            Color badgeText;
            switch (sp.level) {
              case RiskLevel.critical:
                badgeBg = const Color(0xFFFEE2E2); // red-100
                badgeText = const Color(0xFFB91C1C); // red-700
                break;
              case RiskLevel.high:
                badgeBg = const Color(0xFFFFEDD5); // orange-100
                badgeText = const Color(0xFFC2410C); // orange-700
                break;
              case RiskLevel.moderate:
                badgeBg = const Color(0xFFFEF9C3); // yellow-100
                badgeText = const Color(0xFFA16207); // yellow-700
                break;
              case RiskLevel.low:
                badgeBg = const Color(0xFFDCFCE7); // green-100
                badgeText = const Color(0xFF15803D); // green-700
                break;
            }

            return DataRow(
              cells: [
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        sp.id,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                          color: AppColors.nerBlue,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        sp.timestamp,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.slate400,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Text(
                    sp.location,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                      fontSize: 12,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '${sp.rainfall.round()} mm',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slate700,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '${sp.soilMoisture.round()}%',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slate700,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '${sp.slope.round()}°',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slate700,
                    ),
                  ),
                ),
                DataCell(
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${sp.score}% • ${sp.level.label}',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: badgeText,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () {
                          notifier.loadSavedAssessment(sp);
                          _scrollController.animateTo(
                            0,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeOut,
                          );
                        },
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF), // blue-50
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const Text(
                            'Load',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.nerBlue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          notifier.deleteAssessment(sp.id);
                        },
                        icon: const Icon(LucideIcons.trash, size: 14),
                        color: AppColors.slate400,
                        hoverColor: const Color(0xFFFEE2E2),
                        tooltip: 'Delete from history',
                        splashRadius: 16,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSavedCardsMobile(
      PredictionState state, PredictionNotifier notifier) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.savedPredictions.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: AppColors.slate100),
      itemBuilder: (context, idx) {
        final sp = state.savedPredictions[idx];
        Color badgeBg = const Color(0xFFFEE2E2);
        Color badgeText = const Color(0xFFB91C1C);
        if (sp.level == RiskLevel.high) {
          badgeBg = const Color(0xFFFFEDD5);
          badgeText = const Color(0xFFC2410C);
        } else if (sp.level == RiskLevel.moderate) {
          badgeBg = const Color(0xFFFEF9C3);
          badgeText = const Color(0xFFA16207);
        } else if (sp.level == RiskLevel.low) {
          badgeBg = const Color(0xFFDCFCE7);
          badgeText = const Color(0xFF15803D);
        }

        return Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    sp.id,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                      color: AppColors.nerBlue,
                      fontSize: 11,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${sp.score}% • ${sp.level.label}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: badgeText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                sp.location,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sp.timestamp,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.slate400,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                children: [
                  Text(
                    'Rain: ${sp.rainfall.round()}mm',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.slate600,
                    ),
                  ),
                  Text(
                    'Moisture: ${sp.soilMoisture.round()}%',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.slate600,
                    ),
                  ),
                  Text(
                    'Slope: ${sp.slope.round()}°',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.slate600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      notifier.loadSavedAssessment(sp);
                      _scrollController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOut,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEFF6FF),
                      foregroundColor: AppColors.nerBlue,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                    child: const Text(
                      'Load',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => notifier.deleteAssessment(sp.id),
                    icon: const Icon(LucideIcons.trash, size: 14),
                    color: AppColors.slate400,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPrintModal(BuildContext context, PredictionState state) {
    if (state.prediction == null) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: PrintableAssessmentBriefDialog(
          state: state,
        ),
      ),
    );
  }
}

/// Printable Hazard Assessment Brief Dialog matching React modal.
class PrintableAssessmentBriefDialog extends StatelessWidget {
  final PredictionState state;

  const PrintableAssessmentBriefDialog({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final pred = state.prediction!;
    final form = state.formData;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                color: AppColors.slate50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Official Hazard Assessment Brief',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.slate900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Preparing Official Brief for PDF Print Export...',
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: const Icon(LucideIcons.printer, size: 13),
                          label: const Text(
                            'Print / Save PDF',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF2563EB), // blue-600
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Close assessment brief',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(LucideIcons.x, size: 18),
                          color: AppColors.slate400,
                          splashRadius: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Content Area
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Location & Date
                    Container(
                      padding: const EdgeInsets.only(bottom: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.slate200),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'LOCATION & SECTOR',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.slate400,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            form.location,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.slate900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Assessment Date: ${state.assessmentDate.isNotEmpty ? state.assessmentDate : '14 Oct 2026, 12:00'}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Parameters Grid
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.slate200),
                      ),
                      child: Wrap(
                        runSpacing: 8,
                        spacing: 16,
                        children: [
                          _buildGridItem(
                            'Probability Score',
                            '${pred.score}% (${pred.level.label})',
                            highlight: true,
                          ),
                          _buildGridItem(
                            'Observed Rain',
                            '${form.rainfall.round()} mm',
                          ),
                          _buildGridItem(
                            'Forecast Rain (24h)',
                            '${form.forecast.round()} mm',
                          ),
                          _buildGridItem(
                            'Soil Saturation',
                            '${form.soilMoisture.round()}%',
                          ),
                          _buildGridItem(
                            'Slope Angle',
                            '${form.slope.round()}°',
                          ),
                          _buildGridItem(
                            'Elevation',
                            '${form.elevation.round()}m MSL',
                          ),
                          if (state.liveWeather != null)
                            _buildGridItem(
                              'Live Weather',
                              '${state.liveWeather!.temp.toStringAsFixed(1)}°C, ${state.liveWeather!.description}',
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // NDMA Operational Protocol
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB), // amber-50
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                            color: const Color(0xFFFDE68A)), // amber-200
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'NDMA Operational Protocol:',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF78350F), // amber-900
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pred.advisory,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF92400E), // amber-800
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Official Footer
                    Container(
                      padding: const EdgeInsets.only(top: 10),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.slate100),
                        ),
                      ),
                      child: const Text(
                        'Issued by BHARAT-LENS AI Inference Engine • GSI Reference Standard',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColors.slate400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridItem(String label, String value, {bool highlight = false}) {
    return SizedBox(
      width: 220,
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.slate700,
          ),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(color: AppColors.slate500),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: highlight ? AppColors.nerBlue : AppColors.slate900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
