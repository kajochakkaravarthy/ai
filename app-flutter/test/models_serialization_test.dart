import 'package:flutter_test/flutter_test.dart';
import 'package:app_flutter/models/models.dart';

void main() {
  group('Models JSON Serialization Tests', () {
    test('LocationData serialization round-trip', () {
      const loc = LocationData(
        id: 'TEST-001',
        name: 'Munnar',
        state: 'Kerala',
        region: RegionZone.westernGhats,
        lat: 10.0889,
        lng: 77.0595,
        riskScore: 88,
        riskLevel: RiskLevel.high,
        rainfall24h: 145.0,
        soilMoisture: 84.0,
        slope: 36.0,
        elevation: 1532.0,
        historicalIncidents: 17,
        nearbyRoads: 2,
        lastUpdated: '10m ago',
        roadStatus: 'Restricted',
        criticalCorridor: 'NH-85',
      );

      final json = loc.toJson();
      final parsed = LocationData.fromJson(json);

      expect(parsed.id, equals(loc.id));
      expect(parsed.name, equals(loc.name));
      expect(parsed.riskScore, equals(loc.riskScore));
      expect(parsed.region, equals(loc.region));
      expect(parsed.riskLevel, equals(loc.riskLevel));
      expect(parsed.criticalCorridor, equals(loc.criticalCorridor));
    });

    test('Alert serialization round-trip', () {
      const alert = Alert(
        id: 'ALT-TEST',
        locationId: 'TEST-001',
        level: RiskLevel.critical,
        region: RegionZone.westernHimalayas,
        reason: 'Pore-water pressure breached',
        time: '5m ago',
        recommendedAction: 'Evacuate downstream',
        isReviewed: false,
      );

      final json = alert.toJson();
      final parsed = Alert.fromJson(json);

      expect(parsed.id, equals(alert.id));
      expect(parsed.level, equals(RiskLevel.critical));
      expect(parsed.isReviewed, isFalse);
    });

    test('FieldReport serialization round-trip', () {
      const report = FieldReport(
        id: 'RPT-TEST',
        location: 'Joshimath Sunil Ward',
        state: 'Uttarakhand',
        region: RegionZone.westernHimalayas,
        type: 'Slope Crack',
        severity: 'Critical',
        reportedBy: 'GSI Geologist',
        time: '12:00 PM',
        status: 'Verified',
        coordinates: '30.5526, 79.5630',
      );

      final json = report.toJson();
      final parsed = FieldReport.fromJson(json);

      expect(parsed.id, equals(report.id));
      expect(parsed.type, equals('Slope Crack'));
      expect(parsed.status, equals('Verified'));
    });

    test('UserProfile serialization round-trip', () {
      const user = UserProfile(
        id: 'USR-GSI-441',
        name: 'Dr. Rajeshwar Sharma',
        email: 'r.sharma@gsi.gov.in',
        badgeId: 'GSI-GEO-441',
        role: 'GSI Geoscientist',
        organization: 'Geological Survey of India',
        clearanceLevel: 'Level 4',
        assignedRegion: 'Western Himalayas',
        phone: '+91 98450 12044',
        avatarInitials: 'RS',
        avatarBg: 'from-emerald-600 to-teal-700',
      );

      final json = user.toJson();
      final parsed = UserProfile.fromJson(json);

      expect(parsed.id, equals(user.id));
      expect(parsed.role, equals(user.role));
      expect(parsed.badgeId, equals(user.badgeId));
    });

    test('SavedPrediction serialization round-trip', () {
      const pred = SavedPrediction(
        id: 'PRED-001',
        timestamp: '15 Oct 2026, 14:00',
        location: 'Wayanad, Kerala',
        region: 'Western Ghats',
        rainfall: 210,
        soilMoisture: 88,
        slope: 42,
        elevation: 780,
        score: 89,
        level: RiskLevel.critical,
        advisory: 'CRITICAL EVACUATION ADVISORY',
      );

      final json = pred.toJson();
      final parsed = SavedPrediction.fromJson(json);

      expect(parsed.id, equals(pred.id));
      expect(parsed.score, equals(89));
      expect(parsed.level, equals(RiskLevel.critical));
    });
  });
}
