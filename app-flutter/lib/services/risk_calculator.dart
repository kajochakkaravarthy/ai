import 'dart:math' as math;
import '../models/models.dart';

/// Heuristic AI Landslide Risk Index calibrated on Geological Survey of India (GSI)
/// and IMD rainfall threshold curves for Indian hill terrains.
class RiskCalculator {
  RiskCalculator._();

  static LandslidePredictionResult calculateLandslideRisk({
    required double rainfall24h,
    required double soilMoisture,
    required double? slopeDegrees,
    required double elevationMeters,
    double forecastRainfall = 0.0,
    int historicalIncidents = 0,
  }) {
    // 1. Rainfall Factor (Max 35 points):
    // GSI standard: 24h rainfall > 150mm triggers critical landslide probability
    final rainScore = math.min(35.0, (rainfall24h / 200.0) * 35.0);

    // 2. Soil Moisture / Saturation Factor (Max 25 points):
    // Soil saturation > 85% dramatically reduces shear strength of slope regolith
    final soilScore = math.min(25.0, (soilMoisture / 100.0) * 25.0);

    // 3. Slope Angle Gradient Factor (Max 20 points):
    // Slopes > 30 degrees have exponentially higher shear stress (Mohr-Coulomb failure).
    // When terrain slope is unavailable (null), do not substitute a fabricated angle.
    final bool hasSlope = slopeDegrees != null && slopeDegrees.isFinite;
    final double effectiveSlope = hasSlope ? slopeDegrees : 0.0;
    final slopeRatio = hasSlope
        ? math.min(1.0, math.max(0.0, effectiveSlope / 45.0))
        : 0.0;
    final slopeScore = slopeRatio * 20.0;

    // 4. Forecast Rainfall & Atmospheric Wetness (Max 10 points):
    final forecastScore = math.min(10.0, (forecastRainfall / 100.0) * 10.0);

    // 5. Elevation & Topographic Wetness (Max 5 points):
    final elevationScore = math.min(5.0, (elevationMeters / 3000.0) * 5.0);

    // 6. Historical Incidents & Geological Susceptibility (Max 5 points):
    final historyScore = math.min(5.0, historicalIncidents * 0.8);

    final rawScore = rainScore +
        soilScore +
        slopeScore +
        forecastScore +
        elevationScore +
        historyScore;
    final score = math.min(99, math.max(12, rawScore.round()));

    RiskLevel level = RiskLevel.low;
    if (score >= 80) {
      level = RiskLevel.critical;
    } else if (score >= 60) {
      level = RiskLevel.high;
    } else if (score >= 38) {
      level = RiskLevel.moderate;
    }

    final precipContribution =
        (((rainScore + forecastScore) / 45.0) * 100.0).round();
    final precipTotal = rainScore + forecastScore;
    final precipImpact = precipTotal > 32
        ? 'Critical Impact'
        : precipTotal > 20
            ? 'High Impact'
            : precipTotal > 10
                ? 'Medium Impact'
                : 'Low Impact';

    final soilContribution = ((soilScore / 25.0) * 100.0).round();
    final soilImpact = soilMoisture > 80
        ? 'Critical Impact'
        : soilMoisture > 65
            ? 'High Impact'
            : soilMoisture > 45
                ? 'Medium Impact'
                : 'Low Impact';

    final slopeContribution =
        hasSlope ? ((slopeScore / 20.0) * 100.0).round() : 0;
    final slopeImpact = !hasSlope
        ? 'Unavailable'
        : effectiveSlope >= 35
            ? 'Critical Impact'
            : effectiveSlope >= 25
                ? 'High Impact'
                : effectiveSlope >= 15
                    ? 'Medium Impact'
                    : 'Low Impact';

    final geoContribution =
        (((elevationScore + historyScore) / 10.0) * 100.0).round();
    final geoImpact =
        (elevationMeters > 2000 || historicalIncidents > 5)
            ? 'High Impact'
            : 'Medium Impact';

    final factors = [
      LandslideFactor(
        name: 'Precipitation Trigger (24h Rain + Forecast)',
        contribution: precipContribution,
        impact: precipImpact,
        details:
            '${rainfall24h.toStringAsFixed(0)} mm observed in 24h + ${forecastRainfall.toStringAsFixed(0)} mm forecasted',
      ),
      LandslideFactor(
        name: 'Soil Pore-Water Saturation',
        contribution: soilContribution,
        impact: soilImpact,
        details: '${soilMoisture.toStringAsFixed(0)}% saturation level in hill soil column',
      ),
      LandslideFactor(
        name: 'Topographic Slope Gradient',
        contribution: slopeContribution,
        impact: slopeImpact,
        details: !hasSlope
            ? 'Terrain slope unavailable (offline or outside DEM coverage)'
            : (effectiveSlope == 0.0
                ? '0.0° flat terrain'
                : '${effectiveSlope.toStringAsFixed(1)}° terrain slope steepness'),
      ),
      LandslideFactor(
        name: 'Geomorphology & Elevation',
        contribution: geoContribution,
        impact: geoImpact,
        details:
            '${elevationMeters.toStringAsFixed(0)}m MSL altitude with $historicalIncidents historical slide events',
      ),
    ];

    String advisory =
        'Routine regional monitoring active. No immediate evacuation required.';
    bool evacuationRecommended = false;

    if (level == RiskLevel.critical) {
      advisory =
          'CRITICAL ALERT: Threshold failure limits exceeded. Immediate evacuation of downslope settlements, restriction of vehicular transit on vulnerable ghat corridors, and deployment of NDRF/SDRF teams strongly advised.';
      evacuationRecommended = true;
    } else if (level == RiskLevel.high) {
      advisory =
          'HIGH VULNERABILITY: Severe saturation in slope mantle. Suspend heavy traffic on hill cuts, inspect retaining structures, and place emergency response units on high alert.';
    } else if (level == RiskLevel.moderate) {
      advisory =
          'MODERATE WATCH: Elevated soil moisture and slope steepness present. Monitor real-time rain gauge telemetry and issue cautionary travel advisories for mountain highways.';
    }

    return LandslidePredictionResult(
      score: score,
      level: level,
      factors: factors,
      advisory: advisory,
      evacuationRecommended: evacuationRecommended,
    );
  }
}
