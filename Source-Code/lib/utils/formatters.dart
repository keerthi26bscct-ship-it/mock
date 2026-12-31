import '../core/constants/app_constants.dart';
import '../core/enums/storm_enums.dart';

abstract final class AppFormatters {
  static String formatDistance(double distanceKm, DistanceUnit unit) {
    final value = unit == DistanceUnit.kilometers
        ? distanceKm
        : distanceKm * AppConstants.milesPerKilometer;
    return '${value.toStringAsFixed(1)} ${unit.symbol}';
  }

  static String formatSeconds(double seconds) {
    return '${seconds.toStringAsFixed(1)} s';
  }

  static String formatCountdown(int totalSeconds) {
    final clamped = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = clamped ~/ 60;
    final seconds = clamped % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  static String formatRelativeTime(DateTime timestamp, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(timestamp);

    if (diff.inSeconds < 10) return 'Just now';
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  static String formatClockTime(DateTime timestamp) {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
