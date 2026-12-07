import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/services.dart';

/// Top Pan-India high-risk hill stations with typical geomorphic baselines
class PanIndiaPreset {
  final String name;
  final double lat;
  final double lng;
  final double slope;
  final double elevation;
  final int history;
  final String region;

  const PanIndiaPreset({
    required this.name,
    required this.lat,
    required this.lng,
    required this.slope,
    required this.elevation,
    required this.history,
    required this.region,
  });
}

const List<PanIndiaPreset> kPanIndiaPresets = [
  PanIndiaPreset(name: 'Wayanad, Kerala', lat: 11.5543, lng: 76.1340, slope: 41, elevation: 780, history: 18, region: 'Western Ghats'),
  PanIndiaPreset(name: 'Joshimath, Uttarakhand', lat: 30.5526, lng: 79.5630, slope: 38, elevation: 1890, history: 22, region: 'Western Himalayas'),
  PanIndiaPreset(name: 'Shimla, Himachal Pradesh', lat: 31.1048, lng: 77.1734, slope: 35, elevation: 2276, history: 14, region: 'Western Himalayas'),
  PanIndiaPreset(name: 'Ramban (NH-44), J&K', lat: 33.2427, lng: 75.1951, slope: 42, elevation: 1156, history: 28, region: 'Western Himalayas'),
  PanIndiaPreset(name: 'Munnar (Idukki), Kerala', lat: 10.0889, lng: 77.0595, slope: 36, elevation: 1532, history: 15, region: 'Western Ghats'),
  PanIndiaPreset(name: 'Gangtok, Sikkim', lat: 27.3314, lng: 88.6138, slope: 44, elevation: 1650, history: 19, region: 'North-East'),
  PanIndiaPreset(name: 'Darjeeling, West Bengal', lat: 27.0410, lng: 88.2663, slope: 38, elevation: 2042, history: 12, region: 'North-East'),
  PanIndiaPreset(name: 'Raigad (Irshalwadi), Maharashtra', lat: 18.9167, lng: 73.2333, slope: 43, elevation: 620, history: 16, region: 'Western Ghats'),
  PanIndiaPreset(name: 'Aizawl, Mizoram', lat: 23.7307, lng: 92.7173, slope: 42, elevation: 1132, history: 17, region: 'North-East'),
  PanIndiaPreset(name: 'Nilgiris (Ooty), Tamil Nadu', lat: 11.4102, lng: 76.6950, slope: 34, elevation: 2240, history: 11, region: 'Western Ghats'),
];

class PredictionFormValues {
  final String location;
  final double rainfall;
  final double soilMoisture;
  final double slope;
  final double elevation;
  final int history;
  final double forecast;

  const PredictionFormValues({
    this.location = 'Wayanad, Kerala',
    this.rainfall = 165.0,
    this.soilMoisture = 84.0,
    this.slope = 41.0,
    this.elevation = 780.0,
    this.history = 18,
    this.forecast = 45.0,
  });

  PredictionFormValues copyWith({
    String? location,
    double? rainfall,
    double? soilMoisture,
    double? slope,
    double? elevation,
    int? history,
    double? forecast,
  }) {
    return PredictionFormValues(
      location: location ?? this.location,
      rainfall: rainfall ?? this.rainfall,
      soilMoisture: soilMoisture ?? this.soilMoisture,
      slope: slope ?? this.slope,
      elevation: elevation ?? this.elevation,
      history: history ?? this.history,
      forecast: forecast ?? this.forecast,
    );
  }
}

const List<SavedPrediction> kInitialSavedPredictions = [
  SavedPrediction(
    id: 'PRED-INIT-001',
    timestamp: '12 Oct 2026, 14:30',
    location: 'Wayanad (Chooralmala), Kerala',
    region: 'Western Ghats',
    rainfall: 210,
    soilMoisture: 88,
    slope: 42,
    elevation: 780,
    score: 89,
    level: RiskLevel.critical,
    advisory: 'CRITICAL EVACUATION ADVISORY: Regolith pore-water threshold breached on upper riverine slopes.',
  ),
  SavedPrediction(
    id: 'PRED-INIT-002',
    timestamp: '12 Oct 2026, 11:15',
    location: 'Joshimath (Sunil Ward), Uttarakhand',
    region: 'Western Himalayas',
    rainfall: 145,
    soilMoisture: 78,
    slope: 38,
    elevation: 1890,
    score: 82,
    level: RiskLevel.critical,
    advisory: 'HIGH HAZARD: Structural ground subsidence coupled with monsoon seepage along NH-07.',
  ),
];

class PredictionState {
  final PredictionFormValues formData;
  final LiveWeatherData? liveWeather;
  final LandslidePredictionResult? prediction;
  final bool isPredicting;
  final bool isFetchingWeather;
  final String? weatherNotice;
  final bool isSaved;
  final String assessmentDate;
  final List<SavedPrediction> savedPredictions;

  const PredictionState({
    this.formData = const PredictionFormValues(),
    this.liveWeather,
    this.prediction,
    this.isPredicting = false,
    this.isFetchingWeather = false,
    this.weatherNotice,
    this.isSaved = false,
    this.assessmentDate = '',
    this.savedPredictions = kInitialSavedPredictions,
  });

  PredictionState copyWith({
    PredictionFormValues? formData,
    LiveWeatherData? liveWeather,
    LandslidePredictionResult? prediction,
    bool? isPredicting,
    bool? isFetchingWeather,
    String? weatherNotice,
    bool clearWeatherNotice = false,
    bool? isSaved,
    String? assessmentDate,
    List<SavedPrediction>? savedPredictions,
  }) {
    return PredictionState(
      formData: formData ?? this.formData,
      liveWeather: liveWeather ?? this.liveWeather,
      prediction: prediction ?? this.prediction,
      isPredicting: isPredicting ?? this.isPredicting,
      isFetchingWeather: isFetchingWeather ?? this.isFetchingWeather,
      weatherNotice: clearWeatherNotice ? null : (weatherNotice ?? this.weatherNotice),
      isSaved: isSaved ?? this.isSaved,
      assessmentDate: assessmentDate ?? this.assessmentDate,
      savedPredictions: savedPredictions ?? this.savedPredictions,
    );
  }
}

class PredictionNotifier extends Notifier<PredictionState> {
  static const String _storageKey = 'bharat-lens-storage';
  static const String _predictionsSubKey = 'savedPredictions';

  WeatherService? _customWeatherService;

  WeatherService get _weatherService =>
      _customWeatherService ?? WeatherService();

  set customWeatherService(WeatherService service) {
    _customWeatherService = service;
  }

  @override
  PredictionState build() {
    _loadPersistedPredictions();
    return const PredictionState();
  }

  Future<void> _loadPersistedPredictions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final stateMap = decoded['state'] as Map<String, dynamic>? ?? decoded;
        final predsRaw = stateMap[_predictionsSubKey] as List<dynamic>?;

        if (predsRaw != null && predsRaw.isNotEmpty) {
          final loaded = predsRaw
              .map((p) => SavedPrediction.fromJson(p as Map<String, dynamic>))
              .toList();
          state = state.copyWith(savedPredictions: loaded);
        }
      }
    } catch (_) {
      // Graceful fallback to initial default mock predictions
    }
  }

  Future<void> _persistPredictions(List<SavedPrediction> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      Map<String, dynamic> root = {};
      if (raw != null && raw.isNotEmpty) {
        try {
          root = jsonDecode(raw) as Map<String, dynamic>;
        } catch (_) {}
      }

      final stateMap = root['state'] as Map<String, dynamic>? ?? root;
      stateMap[_predictionsSubKey] = list.map((p) => p.toJson()).toList();
      root['state'] = stateMap;

      await prefs.setString(_storageKey, jsonEncode(root));
    } catch (_) {}
  }

  void updateFormData(PredictionFormValues values) {
    state = state.copyWith(formData: values);
  }

  void updateLocation(String location) {
    state = state.copyWith(
      formData: state.formData.copyWith(location: location),
    );
  }

  void updateRainfall(double val) {
    state = state.copyWith(
      formData: state.formData.copyWith(rainfall: val),
    );
  }

  void updateForecast(double val) {
    state = state.copyWith(
      formData: state.formData.copyWith(forecast: val),
    );
  }

  void updateSoilMoisture(double val) {
    state = state.copyWith(
      formData: state.formData.copyWith(soilMoisture: val),
    );
  }

  void updateSlope(double val) {
    state = state.copyWith(
      formData: state.formData.copyWith(slope: val),
    );
  }

  void updateElevation(double val) {
    state = state.copyWith(
      formData: state.formData.copyWith(elevation: val),
    );
  }

  void updateHistory(int val) {
    state = state.copyWith(
      formData: state.formData.copyWith(history: val),
    );
  }

  void selectPreset(PanIndiaPreset preset) {
    state = state.copyWith(
      formData: state.formData.copyWith(
        location: preset.name,
        slope: preset.slope,
        elevation: preset.elevation,
        history: preset.history,
      ),
    );
    triggerLiveWeather(preset.name, lat: preset.lat, lng: preset.lng);
  }

  Future<void> triggerLiveWeather(String cityName, {double? lat, double? lng}) async {
    state = state.copyWith(
      isFetchingWeather: true,
      clearWeatherNotice: true,
    );

    try {
      LiveWeatherData? data;
      if (lat != null && lng != null) {
        data = await _weatherService.fetchWeatherByCoords(lat, lng);
      } else {
        data = await _weatherService.fetchWeatherByCity(cityName);
      }

      if (!ref.mounted) return;

      if (data != null) {
        final liveRain = data.rain1h > 0
            ? data.rain1h * 16.0
            : (data.humidity > 80 ? math.min(110.0, (data.humidity * 1.15).floorToDouble()) : 25.0);
        final liveMoisture = math.min(98.0, math.max(35.0, data.humidity + (data.rain1h > 0 ? 15.0 : 0.0)));
        final liveForecast = data.rain1h > 2.0 ? 60.0 : (data.clouds > 70 ? 35.0 : 15.0);

        state = state.copyWith(
          liveWeather: data,
          formData: state.formData.copyWith(
            rainfall: liveRain,
            soilMoisture: liveMoisture,
            forecast: liveForecast,
          ),
          weatherNotice: 'Live OpenWeatherMap telemetry connected for ${data.name.isNotEmpty ? data.name : cityName}: ${data.temp.toStringAsFixed(1)}°C, ${data.humidity}% humidity, ${data.description}.',
          isFetchingWeather: false,
        );
      } else {
        state = state.copyWith(
          weatherNotice: 'Could not reach OpenWeatherMap API for this location. Using standard station parameters.',
          isFetchingWeather: false,
        );
      }
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(
        weatherNotice: 'Network error connecting to meteorological satellites.',
        isFetchingWeather: false,
      );
    }
  }

  Future<void> executePrediction({Duration delay = const Duration(milliseconds: 800)}) async {
    state = state.copyWith(isPredicting: true, isSaved: false);
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }

    final result = RiskCalculator.calculateLandslideRisk(
      rainfall24h: state.formData.rainfall,
      soilMoisture: state.formData.soilMoisture,
      slopeDegrees: state.formData.slope,
      elevationMeters: state.formData.elevation,
      forecastRainfall: state.formData.forecast,
      historicalIncidents: state.formData.history,
    );

    final now = DateTime.now();
    final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(now);

    state = state.copyWith(
      prediction: result,
      isPredicting: false,
      assessmentDate: formattedDate,
    );
  }

  Future<void> saveAssessment() async {
    if (state.prediction == null) return;
    final pred = state.prediction!;
    final now = DateTime.now();
    final msStr = now.millisecondsSinceEpoch.toString();
    final id = 'PRED-${msStr.length > 6 ? msStr.substring(msStr.length - 6) : msStr}';
    final timestamp = DateFormat('dd MMM yyyy, HH:mm').format(now);

    final newSaved = SavedPrediction(
      id: id,
      timestamp: timestamp,
      location: state.formData.location,
      rainfall: state.formData.rainfall,
      soilMoisture: state.formData.soilMoisture,
      slope: state.formData.slope,
      elevation: state.formData.elevation,
      score: pred.score,
      level: pred.level,
      advisory: pred.advisory,
    );

    final updatedList = [newSaved, ...state.savedPredictions];
    await SoundService().playSuccessChime();
    state = state.copyWith(
      savedPredictions: updatedList,
      isSaved: true,
    );
    await _persistPredictions(updatedList);
  }

  Future<void> deleteAssessment(String id) async {
    final updatedList = state.savedPredictions.where((p) => p.id != id).toList();
    state = state.copyWith(savedPredictions: updatedList);
    await _persistPredictions(updatedList);
  }

  void loadSavedAssessment(SavedPrediction sp) {
    state = state.copyWith(
      formData: state.formData.copyWith(
        location: sp.location,
        rainfall: sp.rainfall,
        soilMoisture: sp.soilMoisture,
        slope: sp.slope,
        elevation: sp.elevation,
        history: 15,
        forecast: 30.0,
      ),
      isSaved: false,
    );

    final result = RiskCalculator.calculateLandslideRisk(
      rainfall24h: sp.rainfall,
      soilMoisture: sp.soilMoisture,
      slopeDegrees: sp.slope,
      elevationMeters: sp.elevation,
      forecastRainfall: 30.0,
      historicalIncidents: 15,
    );

    final now = DateTime.now();
    final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(now);

    state = state.copyWith(
      prediction: result,
      assessmentDate: formattedDate,
    );
  }
}

final predictionProvider =
    NotifierProvider<PredictionNotifier, PredictionState>(
  PredictionNotifier.new,
);
