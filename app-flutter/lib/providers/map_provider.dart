import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/services.dart';

class PinpointTarget {
  final double lat;
  final double lng;
  final String title;
  final String? subtitle;
  final bool isStation;
  final LocationData? stationData;

  const PinpointTarget({
    required this.lat,
    required this.lng,
    required this.title,
    this.subtitle,
    this.isStation = false,
    this.stationData,
  });
}

class InspectedPointData {
  final double lat;
  final double lng;
  final LiveWeatherData? weather;
  final LandslidePredictionResult? risk;
  final bool loading;

  const InspectedPointData({
    required this.lat,
    required this.lng,
    this.weather,
    this.risk,
    this.loading = false,
  });

  InspectedPointData copyWith({
    double? lat,
    double? lng,
    LiveWeatherData? weather,
    LandslidePredictionResult? risk,
    bool? loading,
  }) {
    return InspectedPointData(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      weather: weather ?? this.weather,
      risk: risk ?? this.risk,
      loading: loading ?? this.loading,
    );
  }
}

class MapState {
  final List<LocationData> locations;
  final String regionFilter;
  final String riskFilter;
  final String searchQuery;
  final List<SearchLocationResult> searchResults;
  final bool isSearching;
  final LocationData? selectedLocation;
  final PinpointTarget? pinpointLocation;
  final String activeWeatherLayer; // 'precipitation', 'clouds', 'wind', 'topo', 'imd', 'none'
  final String activeBaseMap; // 'satellite', 'street', 'topo'
  final InspectedPointData? inspectedPoint;
  final LiveWeatherData? selectedLocationWeather;
  final bool isLoadingLocationWeather;

  const MapState({
    this.locations = MockData.riskLocations,
    this.regionFilter = 'All India',
    this.riskFilter = 'All',
    this.searchQuery = '',
    this.searchResults = const [],
    this.isSearching = false,
    this.selectedLocation,
    this.pinpointLocation,
    this.activeWeatherLayer = 'imd',
    this.activeBaseMap = 'satellite',
    this.inspectedPoint,
    this.selectedLocationWeather,
    this.isLoadingLocationWeather = false,
  });

  List<LocationData> get filteredLocations {
    return locations.where((loc) {
      final matchRegion =
          regionFilter == 'All India' || loc.region.label == regionFilter;
      final matchRisk =
          riskFilter == 'All' || loc.riskLevel.label == riskFilter;
      final query = searchQuery.trim().toLowerCase();
      final matchSearch = query.isEmpty ||
          loc.name.toLowerCase().contains(query) ||
          loc.state.toLowerCase().contains(query) ||
          (loc.criticalCorridor?.toLowerCase().contains(query) ?? false);
      return matchRegion && matchRisk && matchSearch;
    }).toList();
  }

  MapState copyWith({
    List<LocationData>? locations,
    String? regionFilter,
    String? riskFilter,
    String? searchQuery,
    List<SearchLocationResult>? searchResults,
    bool? isSearching,
    LocationData? selectedLocation,
    bool clearSelectedLocation = false,
    PinpointTarget? pinpointLocation,
    bool clearPinpointLocation = false,
    String? activeWeatherLayer,
    String? activeBaseMap,
    InspectedPointData? inspectedPoint,
    bool clearInspectedPoint = false,
    LiveWeatherData? selectedLocationWeather,
    bool clearSelectedLocationWeather = false,
    bool? isLoadingLocationWeather,
  }) {
    return MapState(
      locations: locations ?? this.locations,
      regionFilter: regionFilter ?? this.regionFilter,
      riskFilter: riskFilter ?? this.riskFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      searchResults: searchResults ?? this.searchResults,
      isSearching: isSearching ?? this.isSearching,
      selectedLocation: clearSelectedLocation
          ? null
          : (selectedLocation ?? this.selectedLocation),
      pinpointLocation: clearPinpointLocation
          ? null
          : (pinpointLocation ?? this.pinpointLocation),
      activeWeatherLayer: activeWeatherLayer ?? this.activeWeatherLayer,
      activeBaseMap: activeBaseMap ?? this.activeBaseMap,
      inspectedPoint: clearInspectedPoint
          ? null
          : (inspectedPoint ?? this.inspectedPoint),
      selectedLocationWeather: clearSelectedLocationWeather
          ? null
          : (selectedLocationWeather ?? this.selectedLocationWeather),
      isLoadingLocationWeather:
          isLoadingLocationWeather ?? this.isLoadingLocationWeather,
    );
  }
}

class MapNotifier extends Notifier<MapState> {
  final WeatherService _weatherService = WeatherService();
  final LocationSearchService _searchService = LocationSearchService();

  @override
  MapState build() {
    Future.microtask(() => refreshLiveLocations());
    return const MapState();
  }

  /// Ingests live meteorological satellite telemetry for all monitored hazard locations
  Future<void> refreshLiveLocations() async {
    try {
      final live = await _weatherService.fetchLiveRiskLocations(MockData.riskLocations);
      if (!ref.mounted) return;
      state = state.copyWith(locations: live);
    } catch (_) {}
  }

  void setRegionFilter(String region) {
    state = state.copyWith(regionFilter: region);
  }

  void setRiskFilter(String risk) {
    state = state.copyWith(riskFilter: risk);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    if (query.trim().isEmpty) {
      state = state.copyWith(
        searchResults: const [],
        isSearching: false,
      );
    } else {
      performSearch(query);
    }
  }

  Future<void> performSearch(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;
    state = state.copyWith(isSearching: true);

    try {
      final results = await _searchService.searchAll(clean);
      if (!ref.mounted) return;
      state = state.copyWith(
        searchResults: results,
        isSearching: false,
      );
    } catch (_) {
      final localResults = _searchService.searchMonitoredStations(clean);
      if (!ref.mounted) return;
      state = state.copyWith(
        searchResults: localResults,
        isSearching: false,
      );
    }
  }

  Future<void> selectSearchResult(SearchLocationResult result) async {
    state = state.copyWith(
      searchQuery: result.title,
      searchResults: const [],
      isSearching: false,
    );

    if (result.isMonitoredStation && result.stationData != null) {
      final station = result.stationData!;
      final newPinpoint = PinpointTarget(
        lat: station.lat,
        lng: station.lng,
        title: station.name,
        subtitle: '${station.state} • ${station.region.label}',
        isStation: true,
        stationData: station,
      );

      state = state.copyWith(
        pinpointLocation: newPinpoint,
        regionFilter: state.regionFilter == 'All India'
            ? 'All India'
            : (station.region.label == state.regionFilter
                ? state.regionFilter
                : 'All India'),
      );
      selectLocation(station);
      return;
    }

    // Custom geocoded point
    final customPinpoint = PinpointTarget(
      lat: result.lat,
      lng: result.lng,
      title: result.title,
      subtitle: result.subtitle,
      isStation: false,
    );

    state = state.copyWith(
      pinpointLocation: customPinpoint,
      isLoadingLocationWeather: true,
    );

    try {
      final weather = await _weatherService.fetchWeatherByCoords(
        result.lat,
        result.lng,
      );
      final estRain = weather != null
          ? (weather.rain1h > 0
              ? weather.rain1h * 18.0
              : (weather.humidity > 75 ? 55.0 : 15.0))
          : 30.0;
      final estSoil = weather != null ? weather.humidity.toDouble() : 60.0;
      final estSlope = result.lat > 28 || (result.lat < 15 && result.lng < 77)
          ? 33.0
          : 20.0;
      final estElevation = weather?.seaLevel?.toDouble() ??
          (result.lat > 28 ? 1750.0 : 850.0);

      final risk = RiskCalculator.calculateLandslideRisk(
        rainfall24h: estRain,
        soilMoisture: estSoil,
        slopeDegrees: estSlope,
        elevationMeters: estElevation,
        forecastRainfall: weather?.temp ?? 22.0,
        historicalIncidents: 5,
      );

      final customLocation = LocationData(
        id: result.id,
        name: result.title,
        state: result.subtitle,
        region: result.lat > 28
            ? RegionZone.westernHimalayas
            : (result.lat < 16 && result.lng < 78
                ? RegionZone.westernGhats
                : RegionZone.northEast),
        lat: result.lat,
        lng: result.lng,
        riskScore: risk.score,
        riskLevel: risk.level,
        rainfall24h: estRain,
        soilMoisture: estSoil,
        slope: estSlope,
        elevation: estElevation,
        historicalIncidents: 6,
        nearbyRoads: 2,
        lastUpdated: 'Live GPS Pinpoint',
        roadStatus: risk.level == RiskLevel.critical
            ? 'Blocked'
            : (risk.level == RiskLevel.high ? 'Restricted' : 'Open'),
        criticalCorridor:
            'GPS Coordinates: ${result.lat.toStringAsFixed(4)}°N, ${result.lng.toStringAsFixed(4)}°E',
      );

      state = state.copyWith(
        selectedLocation: customLocation,
        selectedLocationWeather: weather,
        isLoadingLocationWeather: false,
      );
    } catch (_) {
      final fallbackRisk = RiskCalculator.calculateLandslideRisk(
        rainfall24h: 30.0,
        soilMoisture: 60.0,
        slopeDegrees: 25.0,
        elevationMeters: 1000.0,
        forecastRainfall: 22.0,
        historicalIncidents: 4,
      );
      final fallbackLocation = LocationData(
        id: result.id,
        name: result.title,
        state: result.subtitle,
        region: result.lat > 28
            ? RegionZone.westernHimalayas
            : (result.lat < 16 && result.lng < 78
                ? RegionZone.westernGhats
                : RegionZone.northEast),
        lat: result.lat,
        lng: result.lng,
        riskScore: fallbackRisk.score,
        riskLevel: fallbackRisk.level,
        rainfall24h: 30.0,
        soilMoisture: 60.0,
        slope: 25.0,
        elevation: 1000.0,
        historicalIncidents: 4,
        nearbyRoads: 2,
        lastUpdated: 'Offline GPS Pinpoint',
        roadStatus: 'Open',
        criticalCorridor:
            'GPS Coordinates: ${result.lat.toStringAsFixed(4)}°N, ${result.lng.toStringAsFixed(4)}°E',
      );
      state = state.copyWith(
        selectedLocation: fallbackLocation,
        isLoadingLocationWeather: false,
      );
    }
  }

  void clearSearch() {
    state = state.copyWith(
      searchQuery: '',
      searchResults: const [],
      isSearching: false,
      clearPinpointLocation: true,
    );
  }

  Future<void> selectLocation(LocationData loc) async {
    state = state.copyWith(
      selectedLocation: loc,
      isLoadingLocationWeather: true,
      clearSelectedLocationWeather: true,
    );

    try {
      final weather = await _weatherService.fetchWeatherByCoords(
        loc.lat,
        loc.lng,
      );
      if (!ref.mounted) return;
      final updatedLoc = weather != null ? loc.withLiveWeather(weather) : loc;
      state = state.copyWith(
        selectedLocation: updatedLoc,
        selectedLocationWeather: weather,
        isLoadingLocationWeather: false,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoadingLocationWeather: false);
    }
  }

  void clearSelectedLocation() {
    state = state.copyWith(
      clearSelectedLocation: true,
      clearSelectedLocationWeather: true,
    );
  }

  void clearPinpoint() {
    state = state.copyWith(clearPinpointLocation: true);
  }

  void setActiveWeatherLayer(String layer) {
    state = state.copyWith(activeWeatherLayer: layer);
  }

  void setActiveBaseMap(String baseMap) {
    state = state.copyWith(activeBaseMap: baseMap);
  }

  Future<void> inspectPoint(double lat, double lng) async {
    state = state.copyWith(
      inspectedPoint: InspectedPointData(lat: lat, lng: lng, loading: true),
    );

    try {
      final weather = await _weatherService.fetchWeatherByCoords(lat, lng);
      final estRain = weather != null
          ? (weather.rain1h > 0
              ? weather.rain1h * 18.0
              : (weather.humidity > 75 ? 45.0 : 10.0))
          : 30.0;
      final estSoil = weather != null ? weather.humidity.toDouble() : 55.0;
      final estSlope =
          lat > 28 || (lat < 15 && lng < 77) ? 32.0 : 18.0;
      final estElevation =
          weather?.seaLevel?.toDouble() ?? (lat > 28 ? 1600.0 : 700.0);

      final risk = RiskCalculator.calculateLandslideRisk(
        rainfall24h: estRain,
        soilMoisture: estSoil,
        slopeDegrees: estSlope,
        elevationMeters: estElevation,
        forecastRainfall: 25.0,
        historicalIncidents: 3,
      );

      if (!ref.mounted) return;
      state = state.copyWith(
        inspectedPoint: InspectedPointData(
          lat: lat,
          lng: lng,
          weather: weather,
          risk: risk,
          loading: false,
        ),
      );
    } catch (_) {
      if (!ref.mounted) return;
      final fallbackSlope = lat > 28 || (lat < 15 && lng < 77) ? 32.0 : 18.0;
      final fallbackElevation = lat > 28 ? 1600.0 : 700.0;
      final fallbackRisk = RiskCalculator.calculateLandslideRisk(
        rainfall24h: 35.0,
        soilMoisture: 58.0,
        slopeDegrees: fallbackSlope,
        elevationMeters: fallbackElevation,
        forecastRainfall: 20.0,
        historicalIncidents: 3,
      );
      state = state.copyWith(
        inspectedPoint: InspectedPointData(
          lat: lat,
          lng: lng,
          risk: fallbackRisk,
          loading: false,
        ),
      );
    }
  }

  void clearInspectedPoint() {
    state = state.copyWith(clearInspectedPoint: true);
  }
}

final mapProvider = NotifierProvider<MapNotifier, MapState>(
  MapNotifier.new,
);
