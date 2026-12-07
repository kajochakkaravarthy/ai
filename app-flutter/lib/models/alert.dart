import 'region_zone.dart';
import 'risk_level.dart';

class Alert {
  final String id;
  final String locationId;
  final RiskLevel level;
  final RegionZone region;
  final String reason;
  final String time;
  final String recommendedAction;
  final bool isReviewed;

  const Alert({
    required this.id,
    required this.locationId,
    required this.level,
    required this.region,
    required this.reason,
    required this.time,
    required this.recommendedAction,
    this.isReviewed = false,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'] as String,
      locationId: json['locationId'] as String,
      level: RiskLevel.fromString(json['level'] as String),
      region: RegionZone.fromString(json['region'] as String),
      reason: json['reason'] as String,
      time: json['time'] as String,
      recommendedAction: json['recommendedAction'] as String,
      isReviewed: json['isReviewed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'locationId': locationId,
      'level': level.label,
      'region': region.label,
      'reason': reason,
      'time': time,
      'recommendedAction': recommendedAction,
      'isReviewed': isReviewed,
    };
  }

  Alert copyWith({
    String? id,
    String? locationId,
    RiskLevel? level,
    RegionZone? region,
    String? reason,
    String? time,
    String? recommendedAction,
    bool? isReviewed,
  }) {
    return Alert(
      id: id ?? this.id,
      locationId: locationId ?? this.locationId,
      level: level ?? this.level,
      region: region ?? this.region,
      reason: reason ?? this.reason,
      time: time ?? this.time,
      recommendedAction: recommendedAction ?? this.recommendedAction,
      isReviewed: isReviewed ?? this.isReviewed,
    );
  }
}
