import 'region_zone.dart';

class FieldReport {
  final String id;
  final String location;
  final String state;
  final RegionZone region;
  final String type; // 'Landslide', 'Road Blockage', 'Slope Crack', etc.
  final String severity; // 'Low', 'Medium', 'High', 'Critical'
  final String reportedBy;
  final String time;
  final String status; // 'Pending', 'Verified', 'Resolved'
  final String? coordinates;

  const FieldReport({
    required this.id,
    required this.location,
    required this.state,
    required this.region,
    required this.type,
    required this.severity,
    required this.reportedBy,
    required this.time,
    required this.status,
    this.coordinates,
  });

  factory FieldReport.fromJson(Map<String, dynamic> json) {
    return FieldReport(
      id: json['id'] as String,
      location: json['location'] as String,
      state: json['state'] as String? ?? 'India',
      region: RegionZone.fromString(json['region'] as String? ?? 'Western Himalayas'),
      type: json['type'] as String,
      severity: json['severity'] as String,
      reportedBy: json['reportedBy'] as String,
      time: json['time'] as String,
      status: json['status'] as String? ?? 'Verified',
      coordinates: json['coordinates'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'location': location,
      'state': state,
      'region': region.label,
      'type': type,
      'severity': severity,
      'reportedBy': reportedBy,
      'time': time,
      'status': status,
      if (coordinates != null) 'coordinates': coordinates,
    };
  }

  FieldReport copyWith({
    String? id,
    String? location,
    String? state,
    RegionZone? region,
    String? type,
    String? severity,
    String? reportedBy,
    String? time,
    String? status,
    String? coordinates,
  }) {
    return FieldReport(
      id: id ?? this.id,
      location: location ?? this.location,
      state: state ?? this.state,
      region: region ?? this.region,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      reportedBy: reportedBy ?? this.reportedBy,
      time: time ?? this.time,
      status: status ?? this.status,
      coordinates: coordinates ?? this.coordinates,
    );
  }
}
