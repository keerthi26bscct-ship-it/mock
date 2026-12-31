import '../core/constants/app_constants.dart';
import '../core/enums/storm_enums.dart';
import '../models/lightning_reading.dart';

class StormCalculatorService {
  const StormCalculatorService();

  double delayToKilometers(double delaySeconds) {
    final safeSeconds = delaySeconds < 0 ? 0.0 : delaySeconds;
    return (safeSeconds * AppConstants.speedOfSoundMetersPerSecond) /
        AppConstants.metersPerKilometer;
  }

  double kilometersToMiles(double distanceKm) {
    return distanceKm * AppConstants.milesPerKilometer;
  }

  double convertDistance(double distanceKm, DistanceUnit unit) {
    return unit == DistanceUnit.kilometers ? distanceKm : kilometersToMiles(distanceKm);
  }

  StormRiskLevel classifyRisk(double delaySeconds) {
    if (delaySeconds < AppConstants.criticalThresholdSeconds) {
      return StormRiskLevel.critical;
    }
    if (delaySeconds < AppConstants.dangerThresholdSeconds) {
      return StormRiskLevel.danger;
    }
    if (delaySeconds <= AppConstants.cautionThresholdSeconds) {
      return StormRiskLevel.caution;
    }
    return StormRiskLevel.safe;
  }

  bool shouldResetAllClearTimer(double delaySeconds) {
    return delaySeconds <= AppConstants.cautionThresholdSeconds;
  }

  /// Expects readings ordered newest-first.
  StormTrend detectTrend(List<LightningReading> readings) {
    if (readings.length < 2) {
      return StormTrend.unknown;
    }

    final newest = readings[0].delaySeconds;
    final previous = readings[1].delaySeconds;
    final delta = newest - previous;

    if (delta <= -AppConstants.trendDeltaSecondsThreshold) {
      return StormTrend.approaching;
    }
    if (delta >= AppConstants.trendDeltaSecondsThreshold) {
      return StormTrend.receding;
    }
    return StormTrend.steady;
  }

  LightningReading buildReading({
    required double delaySeconds,
    DateTime? recordedAt,
    String? note,
  }) {
    final now = recordedAt ?? DateTime.now();
    final sanitizedDelay = double.parse(delaySeconds.clamp(0.5, 180.0).toStringAsFixed(1));
    final distanceKm = delayToKilometers(sanitizedDelay);
    final trimmedNote = note?.trim();

    return LightningReading(
      id: '${now.microsecondsSinceEpoch}',
      delaySeconds: sanitizedDelay,
      distanceKm: distanceKm,
      riskLevel: classifyRisk(sanitizedDelay),
      recordedAt: now,
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
    );
  }
}
