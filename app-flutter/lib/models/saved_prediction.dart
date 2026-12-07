import 'risk_level.dart';

class SavedPrediction {
  final String id;
  final String timestamp;
  final String location;
  final String? region;
  final double rainfall;
  final double soilMoisture;
  final double slope;
  final double elevation;
  final int score;
  final RiskLevel level;
  final String advisory;

  const SavedPrediction({
    required this.id,
    required this.timestamp,
    required this.location,
    this.region,
    required this.rainfall,
    required this.soilMoisture,
    required this.slope,
    required this.elevation,
    required this.score,
    required this.level,
    required this.advisory,
  });

  factory SavedPrediction.fromJson(Map<String, dynamic> json) {
    return SavedPrediction(
      id: json['id'] as String,
      timestamp: json['timestamp'] as String,
      location: json['location'] as String,
      region: json['region'] as String?,
      rainfall: (json['rainfall'] as num).toDouble(),
      soilMoisture: (json['soilMoisture'] as num).toDouble(),
      slope: (json['slope'] as num).toDouble(),
      elevation: (json['elevation'] as num).toDouble(),
      score: (json['score'] as num).toInt(),
      level: RiskLevel.fromString(json['level'] as String),
      advisory: json['advisory'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp,
      'location': location,
      if (region != null) 'region': region,
      'rainfall': rainfall,
      'soilMoisture': soilMoisture,
      'slope': slope,
      'elevation': elevation,
      'score': score,
      'level': level.label,
      'advisory': advisory,
    };
  }
}
