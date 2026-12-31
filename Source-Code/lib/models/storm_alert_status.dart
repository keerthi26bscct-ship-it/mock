import '../core/enums/storm_enums.dart';

class StormAlertStatus {
  const StormAlertStatus({
    required this.riskLevel,
    required this.trend,
    required this.allClearRemainingSeconds,
    required this.isAllClearRunning,
    this.latestDistanceKm,
    this.latestDelaySeconds,
  });

  final StormRiskLevel riskLevel;
  final StormTrend trend;
  final int allClearRemainingSeconds;
  final bool isAllClearRunning;
  final double? latestDistanceKm;
  final double? latestDelaySeconds;

  bool get hasActiveReading => latestDistanceKm != null;
  bool get isShelterActive => isAllClearRunning && allClearRemainingSeconds > 0;
}
