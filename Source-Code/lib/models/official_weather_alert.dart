enum OfficialAlertTier {
  normal('Normal'),
  watch('Watch'),
  warning('Warning');

  const OfficialAlertTier(this.label);

  final String label;
}

class OfficialWeatherAlert {
  const OfficialWeatherAlert({
    required this.id,
    required this.event,
    required this.tier,
    required this.severity,
    required this.headline,
    required this.instruction,
    required this.areaDesc,
    this.effective,
    this.expires,
    this.source = 'National Weather Service (api.weather.gov)',
  });

  final String id;
  final String event;
  final OfficialAlertTier tier;
  final String severity;
  final String headline;
  final String instruction;
  final String areaDesc;
  final DateTime? effective;
  final DateTime? expires;
  final String source;

  bool get isThunderstormRelated {
    final lower = '$event $headline'.toLowerCase();
    return lower.contains('thunderstorm') ||
        lower.contains('lightning') ||
        lower.contains('severe storm') ||
        lower.contains('tornado') ||
        lower.contains('flash flood');
  }

  static OfficialAlertTier classifyTier({
    required String event,
    required String severity,
  }) {
    final lowerEvent = event.toLowerCase();
    final lowerSeverity = severity.toLowerCase();
    if (lowerEvent.contains('warning') ||
        lowerSeverity == 'extreme' ||
        lowerSeverity == 'severe') {
      return OfficialAlertTier.warning;
    }
    if (lowerEvent.contains('watch') ||
        lowerEvent.contains('advisory') ||
        lowerSeverity == 'moderate') {
      return OfficialAlertTier.watch;
    }
    return OfficialAlertTier.normal;
  }

  factory OfficialWeatherAlert.fromNwsFeature(Map<String, dynamic> feature) {
    final props = feature['properties'] as Map<String, dynamic>? ?? const {};
    final event = props['event'] as String? ?? 'Weather Alert';
    final severity = props['severity'] as String? ?? 'Unknown';
    final headline = props['headline'] as String? ?? event;
    final instruction = (props['instruction'] as String?)?.trim();
    final description = (props['description'] as String?)?.trim();

    return OfficialWeatherAlert(
      id: feature['id'] as String? ?? '${event}_${props['effective'] ?? ''}',
      event: event,
      tier: classifyTier(event: event, severity: severity),
      severity: severity,
      headline: headline,
      instruction: (instruction != null && instruction.isNotEmpty)
          ? instruction
          : (description != null && description.isNotEmpty)
              ? description
              : 'Follow official local safety guidance and stay sheltered.',
      areaDesc: props['areaDesc'] as String? ?? 'Selected Area',
      effective: DateTime.tryParse(props['effective'] as String? ?? ''),
      expires: DateTime.tryParse(props['expires'] as String? ?? ''),
    );
  }
}
