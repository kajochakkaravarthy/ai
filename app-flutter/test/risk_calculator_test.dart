import 'package:flutter_test/flutter_test.dart';
import 'package:app_flutter/models/models.dart';
import 'package:app_flutter/services/risk_calculator.dart';

void main() {
  group('RiskCalculator GSI Heuristic Formula Tests', () {
    test('Calculates Critical Risk for severe rainfall on steep slopes (e.g. Wayanad)', () {
      final result = RiskCalculator.calculateLandslideRisk(
        rainfall24h: 210,
        soilMoisture: 88,
        slopeDegrees: 42,
        elevationMeters: 780,
        forecastRainfall: 50,
        historicalIncidents: 18,
      );

      expect(result.score, greaterThanOrEqualTo(80));
      expect(result.level, equals(RiskLevel.critical));
      expect(result.evacuationRecommended, isTrue);
      expect(result.advisory, contains('CRITICAL ALERT'));
      expect(result.factors.length, equals(4));
    });

    test('Calculates High Risk for moderate-high rainfall with ground saturation', () {
      final result = RiskCalculator.calculateLandslideRisk(
        rainfall24h: 110,
        soilMoisture: 72,
        slopeDegrees: 32,
        elevationMeters: 1200,
        forecastRainfall: 20,
        historicalIncidents: 8,
      );

      expect(result.score, inInclusiveRange(60, 79));
      expect(result.level, equals(RiskLevel.high));
      expect(result.evacuationRecommended, isFalse);
      expect(result.advisory, contains('HIGH VULNERABILITY'));
    });

    test('Calculates Moderate Watch for low-moderate conditions', () {
      final result = RiskCalculator.calculateLandslideRisk(
        rainfall24h: 65,
        soilMoisture: 60,
        slopeDegrees: 25,
        elevationMeters: 1000,
        forecastRainfall: 15,
        historicalIncidents: 3,
      );

      expect(result.score, inInclusiveRange(38, 59));
      expect(result.level, equals(RiskLevel.moderate));
      expect(result.advisory, contains('MODERATE WATCH'));
    });

    test('Calculates Low Risk for calm conditions', () {
      final result = RiskCalculator.calculateLandslideRisk(
        rainfall24h: 5,
        soilMoisture: 25,
        slopeDegrees: 10,
        elevationMeters: 300,
        forecastRainfall: 0,
        historicalIncidents: 0,
      );

      expect(result.score, lessThan(38));
      expect(result.level, equals(RiskLevel.low));
      expect(result.advisory, contains('Routine regional monitoring'));
    });
  });
}
