import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/services.dart';

class StateHazardRank {
  final String state;
  final int score;
  final int slides;

  const StateHazardRank({
    required this.state,
    required this.score,
    required this.slides,
  });
}

class MonthlyIncidence {
  final String month;
  final double westernHimalayas;
  final double westernGhats;
  final double northEast;

  const MonthlyIncidence({
    required this.month,
    required this.westernHimalayas,
    required this.westernGhats,
    required this.northEast,
  });
}

class StationRainfallRisk {
  final String id;
  final String name;
  final double rainfall;
  final double riskScore;

  const StationRainfallRisk({
    required this.id,
    required this.name,
    required this.rainfall,
    required this.riskScore,
  });
}

class AnalyticsState {
  final String selectedRegion;
  final List<LocationData> locations;
  final List<StateHazardRank> stateHazardData;
  final List<MonthlyIncidence> seasonalDynamics;

  const AnalyticsState({
    this.selectedRegion = 'All India',
    this.locations = MockData.riskLocations,
    this.stateHazardData = const [
      StateHazardRank(state: 'Kerala', score: 93, slides: 28),
      StateHazardRank(state: 'Uttarakhand', score: 91, slides: 24),
      StateHazardRank(state: 'J&K', score: 88, slides: 31),
      StateHazardRank(state: 'Sikkim', score: 87, slides: 23),
      StateHazardRank(state: 'Himachal', score: 86, slides: 21),
      StateHazardRank(state: 'Maharashtra', score: 83, slides: 18),
      StateHazardRank(state: 'Meghalaya', score: 81, slides: 16),
      StateHazardRank(state: 'Karnataka', score: 79, slides: 16),
      StateHazardRank(state: 'Tamil Nadu', score: 77, slides: 12),
    ],
    this.seasonalDynamics = const [
      MonthlyIncidence(month: 'Jan', westernHimalayas: 6, westernGhats: 1, northEast: 2),
      MonthlyIncidence(month: 'Feb', westernHimalayas: 8, westernGhats: 1, northEast: 3),
      MonthlyIncidence(month: 'Mar', westernHimalayas: 9, westernGhats: 2, northEast: 5),
      MonthlyIncidence(month: 'Apr', westernHimalayas: 7, westernGhats: 4, northEast: 12),
      MonthlyIncidence(month: 'May', westernHimalayas: 11, westernGhats: 12, northEast: 24),
      MonthlyIncidence(month: 'Jun', westernHimalayas: 28, westernGhats: 46, northEast: 54),
      MonthlyIncidence(month: 'Jul', westernHimalayas: 58, westernGhats: 64, northEast: 62),
      MonthlyIncidence(month: 'Aug', westernHimalayas: 52, westernGhats: 58, northEast: 56),
      MonthlyIncidence(month: 'Sep', westernHimalayas: 32, westernGhats: 38, northEast: 40),
      MonthlyIncidence(month: 'Oct', westernHimalayas: 12, westernGhats: 24, northEast: 18),
      MonthlyIncidence(month: 'Nov', westernHimalayas: 7, westernGhats: 16, northEast: 6),
      MonthlyIncidence(month: 'Dec', westernHimalayas: 9, westernGhats: 3, northEast: 3),
    ],
  });

  List<LocationData> get filteredLocations {
    if (selectedRegion == 'All India') return locations;
    return locations
        .where((l) => l.region.label.toLowerCase() == selectedRegion.toLowerCase())
        .toList();
  }

  List<StationRainfallRisk> get rainfallVsRisk {
    return filteredLocations.take(6).map((loc) {
      final shortName = loc.name.split('(')[0].split(',')[0].trim();
      return StationRainfallRisk(
        id: loc.id,
        name: shortName,
        rainfall: loc.rainfall24h.toDouble(),
        riskScore: loc.riskScore.toDouble(),
      );
    }).toList();
  }

  List<LocationData> get topCriticalHotspots {
    final list = [...filteredLocations];
    list.sort((a, b) => b.riskScore.compareTo(a.riskScore));
    return list.take(5).toList();
  }

  LocationData? get highestRiskLocation {
    if (filteredLocations.isEmpty) return null;
    return topCriticalHotspots.first;
  }

  int get blockedCorridorsCount {
    return filteredLocations.where((l) => l.roadStatus == 'Blocked').length;
  }

  double get averageRiskScore {
    if (filteredLocations.isEmpty) return 0.0;
    final total = filteredLocations.fold<double>(
        0.0, (acc, curr) => acc + curr.riskScore);
    return total / filteredLocations.length;
  }

  double get meanSoilSaturation {
    if (filteredLocations.isEmpty) return 0.0;
    final total = filteredLocations.fold<double>(
        0.0, (acc, curr) => acc + curr.soilMoisture);
    return total / filteredLocations.length;
  }

  AnalyticsState copyWith({
    String? selectedRegion,
    List<LocationData>? locations,
    List<StateHazardRank>? stateHazardData,
    List<MonthlyIncidence>? seasonalDynamics,
  }) {
    return AnalyticsState(
      selectedRegion: selectedRegion ?? this.selectedRegion,
      locations: locations ?? this.locations,
      stateHazardData: stateHazardData ?? this.stateHazardData,
      seasonalDynamics: seasonalDynamics ?? this.seasonalDynamics,
    );
  }
}

class AnalyticsNotifier extends Notifier<AnalyticsState> {
  @override
  AnalyticsState build() => const AnalyticsState();

  void setSelectedRegion(String region) {
    state = state.copyWith(selectedRegion: region);
  }
}

final analyticsProvider =
    NotifierProvider<AnalyticsNotifier, AnalyticsState>(AnalyticsNotifier.new);
