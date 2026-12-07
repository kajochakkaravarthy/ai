enum RiskLevel {
  low('Low'),
  moderate('Moderate'),
  high('High'),
  critical('Critical');

  const RiskLevel(this.label);
  final String label;

  static RiskLevel fromString(String value) {
    switch (value.toLowerCase()) {
      case 'critical':
        return RiskLevel.critical;
      case 'high':
        return RiskLevel.high;
      case 'moderate':
        return RiskLevel.moderate;
      case 'low':
      default:
        return RiskLevel.low;
    }
  }

  String toJson() => label;
}
