import 'package:material_ui/material_ui.dart';

import '../../core/enums/storm_enums.dart';
import '../../models/storm_alert_status.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../common/status_badge.dart';

/// Prominent rounded thunderstorm safety alert card driven by the user's
/// latest lightning reading and active 30-30 shelter state.
class SafetyAlertCard extends StatelessWidget {
  const SafetyAlertCard({
    super.key,
    required this.status,
    required this.unit,
    required this.onAction,
  });

  final StormAlertStatus status;
  final DistanceUnit unit;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.stormColors;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final level = status.riskLevel;
    final accent = palette.foregroundFor(level);
    final container = palette.containerFor(level);

    final icon = switch (level) {
      StormRiskLevel.safe => Icons.notifications_active_outlined,
      StormRiskLevel.caution => Icons.warning_amber_rounded,
      StormRiskLevel.danger => Icons.thunderstorm_rounded,
      StormRiskLevel.critical => Icons.bolt_rounded,
    };

    final advisoryTitle = status.hasActiveReading
        ? '${level.headline} (${AppFormatters.formatDistance(status.latestDistanceKm!, unit)})'
        : 'Thunderstorm Watch Advisory';

    final advisoryMessage = status.hasActiveReading
        ? level.guidance
        : 'If thunder is heard, move indoors right away and avoid windows, plumbing, and corded electronics.';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAction,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: accent, width: 5),
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: container,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusBadge(
                          label: status.hasActiveReading ? level.label : 'Advisory',
                          foregroundColor: accent,
                          backgroundColor: container,
                        ),
                        const Spacer(),
                        if (status.trend != StormTrend.unknown)
                          Text(
                            status.trend.label,
                            style: textTheme.labelSmall?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      advisoryTitle,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      advisoryMessage,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
