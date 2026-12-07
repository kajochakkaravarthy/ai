import 'dart:math' as math;
import 'region_zone.dart';
import 'risk_level.dart';
import 'weather_data.dart';
import '../services/risk_calculator.dart';

class LocationData {
  final String id;
  final String name;
  final String state;
  final RegionZone region;
  final double lat;
  final double lng;
  final int riskScore;
  final RiskLevel riskLevel;
  final double rainfall24h;
  final double soilMoisture;
  final double? slope;
  final double elevation;
  final int historicalIncidents;
  final int nearbyRoads;
  final String lastUpdated;
  final String roadStatus; // 'Open', 'Restricted', 'Blocked'
  final String? criticalCorridor;
  final LiveWeatherData? liveWeather;
  final bool isLiveWeather;

  const LocationData({
    required this.id,
    required this.name,
    required this.state,
    required this.region,
    required this.lat,
    required this.lng,
    required this.riskScore,
    required this.riskLevel,
    required this.rainfall24h,
    required this.soilMoisture,
    required this.slope,
    required this.elevation,
    required this.historicalIncidents,
    required this.nearbyRoads,
    required this.lastUpdated,
    required this.roadStatus,
    this.criticalCorridor,
    this.liveWeather,
    this.isLiveWeather = false,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      id: json['id'] as String,
      name: json['name'] as String,
      state: json['state'] as String,
      region: RegionZone.fromString(json['region'] as String),
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      riskScore: (json['riskScore'] as num).toInt(),
      riskLevel: RiskLevel.fromString(json['riskLevel'] as String),
      rainfall24h: (json['rainfall24h'] as num).toDouble(),
      soilMoisture: (json['soilMoisture'] as num).toDouble(),
      slope: (json['slope'] as num?)?.toDouble(),
      elevation: (json['elevation'] as num).toDouble(),
      historicalIncidents: (json['historicalIncidents'] as num).toInt(),
      nearbyRoads: (json['nearbyRoads'] as num).toInt(),
      lastUpdated: json['lastUpdated'] as String? ?? 'Recently',
      roadStatus: json['roadStatus'] as String? ?? 'Open',
      criticalCorridor: json['criticalCorridor'] as String?,
      isLiveWeather: json['isLiveWeather'] as bool? ?? false,
      liveWeather: json['liveWeather'] != null
          ? LiveWeatherData.fromOwmJson(json['liveWeather'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'state': state,
      'region': region.label,
      'lat': lat,
      'lng': lng,
      'riskScore': riskScore,
      'riskLevel': riskLevel.label,
      'rainfall24h': rainfall24h,
      'soilMoisture': soilMoisture,
      if (slope != null) 'slope': slope,
      'elevation': elevation,
      'historicalIncidents': historicalIncidents,
      'nearbyRoads': nearbyRoads,
      'lastUpdated': lastUpdated,
      'roadStatus': roadStatus,
      if (criticalCorridor != null) 'criticalCorridor': criticalCorridor,
      'isLiveWeather': isLiveWeather,
      if (liveWeather != null) 'liveWeather': liveWeather!.toJson(),
    };
  }

  LocationData copyWith({
    String? id,
    String? name,
    String? state,
    RegionZone? region,
    double? lat,
    double? lng,
    int? riskScore,
    RiskLevel? riskLevel,
    double? rainfall24h,
    double? soilMoisture,
    double? slope,
    bool clearSlope = false,
    double? elevation,
    int? historicalIncidents,
    int? nearbyRoads,
    String? lastUpdated,
    String? roadStatus,
    String? criticalCorridor,
    LiveWeatherData? liveWeather,
    bool? isLiveWeather,
  }) {
    return LocationData(
      id: id ?? this.id,
      name: name ?? this.name,
      state: state ?? this.state,
      region: region ?? this.region,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      riskScore: riskScore ?? this.riskScore,
      riskLevel: riskLevel ?? this.riskLevel,
      rainfall24h: rainfall24h ?? this.rainfall24h,
      soilMoisture: soilMoisture ?? this.soilMoisture,
      slope: clearSlope ? null : (slope ?? this.slope),
      elevation: elevation ?? this.elevation,
      historicalIncidents: historicalIncidents ?? this.historicalIncidents,
      nearbyRoads: nearbyRoads ?? this.nearbyRoads,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      roadStatus: roadStatus ?? this.roadStatus,
      criticalCorridor: criticalCorridor ?? this.criticalCorridor,
      liveWeather: liveWeather ?? this.liveWeather,
      isLiveWeather: isLiveWeather ?? this.isLiveWeather,
    );
  }

  /// Derives dynamic geotechnical risk score and updates soil moisture/rainfall
  /// using live meteorological telemetry.
  LocationData withLiveWeather(LiveWeatherData weather) {
    // 1. Live 24h precipitation estimate:
    // If live sensor reports rain (rain1h > 0), extrapolate 24h accumulation.
    // If humidity is high (>80%), estimate atmospheric saturation.
    final liveRain = weather.rain1h > 0
        ? math.max(weather.rain1h * 16.0, 15.0)
        : (weather.humidity > 85
            ? (weather.humidity * 0.75)
            : (weather.humidity > 70 ? 25.0 : 8.0));

    // 2. Live pore-water saturation derived from atmospheric humidity and live precipitation
    final liveSoil = math.min(
      98.0,
      math.max(25.0, weather.humidity * 1.05 + (weather.rain1h > 0 ? 15.0 : 0.0)),
    );

    // 3. Live short-term forecast
    final liveForecast =
        weather.rain1h > 2.0 ? 65.0 : (weather.clouds > 65 ? 30.0 : 10.0);

    // 4. Compute GSI calibrated risk score
    final riskResult = RiskCalculator.calculateLandslideRisk(
      rainfall24h: liveRain,
      soilMoisture: liveSoil,
      slopeDegrees: slope,
      elevationMeters: elevation,
      forecastRainfall: liveForecast,
      historicalIncidents: historicalIncidents,
    );

    final updatedRoadStatus = riskResult.level == RiskLevel.critical
        ? 'Blocked'
        : (riskResult.level == RiskLevel.high ? 'Restricted' : 'Open');

    return copyWith(
      riskScore: riskResult.score,
      riskLevel: riskResult.level,
      rainfall24h: (liveRain * 10).roundToDouble() / 10.0,
      soilMoisture: (liveSoil * 10).roundToDouble() / 10.0,
      lastUpdated: 'Live telemetry (just now)',
      roadStatus: updatedRoadStatus,
      liveWeather: weather,
      isLiveWeather: true,
    );
  }
}
