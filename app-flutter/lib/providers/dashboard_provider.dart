import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/services.dart';

class SpotlightStation {
  final String name;
  final double lat;
  final double lng;
  final String region;

  const SpotlightStation({
    required this.name,
    required this.lat,
    required this.lng,
    required this.region,
  });
}

const kDefaultSpotlightStation = SpotlightStation(
  name: 'Wayanad, Kerala',
  lat: 11.5543,
  lng: 76.1340,
  region: 'Western Ghats',
);

const List<SpotlightStation> kSpotlightStations = [
  kDefaultSpotlightStation,
  SpotlightStation(
    name: 'Joshimath, Uttarakhand',
    lat: 30.5526,
    lng: 79.5630,
    region: 'Western Himalayas',
  ),
  SpotlightStation(
    name: 'Shimla, HP',
    lat: 31.1048,
    lng: 77.1734,
    region: 'Western Himalayas',
  ),
  SpotlightStation(
    name: 'Gangtok, Sikkim',
    lat: 27.3314,
    lng: 88.6138,
    region: 'North-East',
  ),
  SpotlightStation(
    name: 'Ramban, J&K',
    lat: 33.2427,
    lng: 75.1951,
    region: 'Western Himalayas',
  ),
];

class DashboardState {
  final String selectedRegion;
  final SpotlightStation activeSpotlight;
  final LiveWeatherData? liveWeather;
  final bool isLoadingWeather;
  final List<LocationData> allLocations;

  const DashboardState({
    this.selectedRegion = 'All India',
    this.activeSpotlight = kDefaultSpotlightStation,
    this.liveWeather,
    this.isLoadingWeather = false,
    this.allLocations = const [],
  });

  List<LocationData> get _effectiveLocations =>
      allLocations.isEmpty ? MockData.riskLocations : allLocations;

  List<LocationData> get activeLocations {
    if (selectedRegion == 'All India') return _effectiveLocations;
    return _effectiveLocations
        .where((loc) => loc.region.label == selectedRegion)
        .toList();
  }

  int get highRiskCount => activeLocations
      .where((loc) =>
          loc.riskLevel == RiskLevel.high || loc.riskLevel == RiskLevel.critical)
      .length;

  int get criticalCount => activeLocations
      .where((loc) => loc.riskLevel == RiskLevel.critical)
      .length;

  int get blockedRoadsCount =>
      activeLocations.where((loc) => loc.roadStatus == 'Blocked').length;

  int get monitoredStationsCount => activeLocations.length;

  DashboardState copyWith({
    String? selectedRegion,
    SpotlightStation? activeSpotlight,
    LiveWeatherData? liveWeather,
    bool? isLoadingWeather,
    List<LocationData>? allLocations,
  }) {
    return DashboardState(
      selectedRegion: selectedRegion ?? this.selectedRegion,
      activeSpotlight: activeSpotlight ?? this.activeSpotlight,
      liveWeather: liveWeather ?? this.liveWeather,
      isLoadingWeather: isLoadingWeather ?? this.isLoadingWeather,
      allLocations: allLocations ?? this.allLocations,
    );
  }
}

class DashboardNotifier extends Notifier<DashboardState> {
  final WeatherService _weatherService = WeatherService();

  @override
  DashboardState build() {
    // Initial fetch for spotlight weather and live satellite locations
    Future.microtask(() async {
      refreshSpotlightWeather();
      refreshLiveLocations();
    });
    return const DashboardState();
  }

  Future<void> refreshLiveLocations() async {
    try {
      final live = await _weatherService.fetchLiveRiskLocations(MockData.riskLocations);
      if (!ref.mounted) return;
      state = state.copyWith(allLocations: live);
    } catch (_) {}
  }

  void setSelectedRegion(String region) {
    state = state.copyWith(selectedRegion: region);
  }

  void setActiveSpotlight(SpotlightStation station) {
    state = state.copyWith(activeSpotlight: station);
    refreshSpotlightWeather();
  }

  Future<void> refreshSpotlightWeather() async {
    state = state.copyWith(isLoadingWeather: true);
    try {
      final weather = await _weatherService.fetchWeatherByCoords(
        state.activeSpotlight.lat,
        state.activeSpotlight.lng,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        liveWeather: weather,
        isLoadingWeather: false,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoadingWeather: false);
    }
  }
}

final dashboardProvider =
    NotifierProvider<DashboardNotifier, DashboardState>(
  DashboardNotifier.new,
);
