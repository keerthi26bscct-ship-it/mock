enum StormRiskLevel {
  safe(
    label: 'Low Risk',
    shortLabel: 'Safe',
    headline: 'Storm appears distant',
    guidance: 'Keep monitoring the sky and stay alert for changing clouds or sudden wind shifts.',
  ),
  caution(
    label: 'Caution',
    shortLabel: 'Caution',
    headline: 'Storm is within striking range',
    guidance: 'Wrap up outdoor activities now and move closer to a sturdy enclosed building.',
  ),
  danger(
    label: 'High Risk',
    shortLabel: 'Danger',
    headline: 'Seek sturdy shelter immediately',
    guidance: 'Lightning can strike well ahead of the rain. Stay indoors away from windows and plumbing.',
  ),
  critical(
    label: 'Severe Danger',
    shortLabel: 'Critical',
    headline: 'Lightning is overhead — stay inside',
    guidance: 'Do not go outdoors, avoid corded devices and running water, and wait 30 minutes after the last thunder.',
  );

  const StormRiskLevel({
    required this.label,
    required this.shortLabel,
    required this.headline,
    required this.guidance,
  });

  final String label;
  final String shortLabel;
  final String headline;
  final String guidance;
}

enum StormTrend {
  approaching('Approaching', 'Storm is moving closer — shelter immediately.'),
  steady('Steady', 'Distance is roughly constant — stay vigilant.'),
  receding('Moving Away', 'Keep sheltering until 30 minutes after the last thunder.'),
  unknown('Insufficient Data', 'Log at least two flashes to track movement.');

  const StormTrend(this.label, this.description);

  final String label;
  final String description;
}

enum DistanceUnit {
  kilometers('km', 'Kilometers'),
  miles('mi', 'Miles');

  const DistanceUnit(this.symbol, this.label);

  final String symbol;
  final String label;
}

enum SafetyCategory {
  all('All'),
  indoors('Indoors'),
  outdoors('Outdoors'),
  vehicle('Vehicle'),
  school('At School'),
  water('Near Water'),
  firstAid('First Aid'),
  myths('Myths');

  const SafetyCategory(this.label);

  final String label;
}

enum ChecklistCategory {
  all('All'),
  homePrep('Pre-Storm'),
  emergencyKit('Emergency Kit'),
  duringStorm('During Storm'),
  afterStorm('After Storm');

  const ChecklistCategory(this.label);

  final String label;
}
