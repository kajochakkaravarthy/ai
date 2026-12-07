import 'risk_level.dart';

class LandslideFactor {
  final String name;
  final int contribution;
  final String impact; // 'Low Impact', 'Medium Impact', 'High Impact', 'Critical Impact'
  final String details;

  const LandslideFactor({
    required this.name,
    required this.contribution,
    required this.impact,
    required this.details,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'contribution': contribution,
        'impact': impact,
        'details': details,
      };
}

class LandslidePredictionResult {
  final int score;
  final RiskLevel level;
  final List<LandslideFactor> factors;
  final String advisory;
  final bool evacuationRecommended;

  const LandslidePredictionResult({
    required this.score,
    required this.level,
    required this.factors,
    required this.advisory,
    required this.evacuationRecommended,
  });

  Map<String, dynamic> toJson() => {
        'score': score,
        'level': level.label,
        'factors': factors.map((f) => f.toJson()).toList(),
        'advisory': advisory,
        'evacuationRecommended': evacuationRecommended,
      };
}
