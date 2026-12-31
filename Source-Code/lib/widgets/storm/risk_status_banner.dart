import 'package:material_ui/material_ui.dart';

import '../../core/enums/storm_enums.dart';
import '../../models/storm_alert_status.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';

class RiskStatusBanner extends StatelessWidget {
  const RiskStatusBanner({
    super.key,
    required this.status,
    required this.unit,
    required this.onTrackNow,
  });

  final StormAlertStatus status;
  final DistanceUnit unit;
  final VoidCallback onTrackNow;

  @override
  Widget build(BuildContext context) {
    final palette = context.stormColors;
    final accent = switch (status.riskLevel) {
      StormRiskLevel.safe => const Color(0xFF34D399),
      StormRiskLevel.caution => const Color(0xFFFBBF24),
      StormRiskLevel.danger => const Color(0xFFFB923C),
      StormRiskLevel.critical => const Color(0xFFF87171),
    };

    final gradientEnd = switch (status.riskLevel) {
      StormRiskLevel.safe => palette.heroEnd,
      StormRiskLevel.caution => const Color(0xFF7C4A0A),
      StormRiskLevel.danger => const Color(0xFF8A2C0F),
      StormRiskLevel.critical => const Color(0xFF7F1D1D),
    };

    final icon = switch (status.riskLevel) {
      StormRiskLevel.safe => Icons.verified_user_outlined,
      StormRiskLevel.caution => Icons.warning_amber_rounded,
      StormRiskLevel.danger => Icons.thunderstorm_outlined,
      StormRiskLevel.critical => Icons.bolt_rounded,
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [palette.heroStart, gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withValues(alpha: 0.55)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 15, color: accent),
                    const SizedBox(width: 6),
                    Text(
                      status.riskLevel.label.toUpperCase(),
                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (status.hasActiveReading)
                Text(
                  AppFormatters.formatDistance(status.latestDistanceKm!, unit),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            status.riskLevel.headline,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            status.riskLevel.guidance,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onTrackNow,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: palette.heroStart,
                ),
                icon: const Icon(Icons.bolt),
                label: const Text('Track Lightning'),
              ),
              if (status.trend != StormTrend.unknown)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        status.trend == StormTrend.approaching
                            ? Icons.trending_down
                            : status.trend == StormTrend.receding
                                ? Icons.trending_up
                                : Icons.trending_flat,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        status.trend.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
