import 'package:material_ui/material_ui.dart';

import '../../core/enums/storm_enums.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../common/status_badge.dart';

class FlashBangTimerCard extends StatelessWidget {
  const FlashBangTimerCard({
    super.key,
    required this.isRunning,
    required this.elapsedSeconds,
    required this.previewDistanceKm,
    required this.previewRisk,
    required this.unit,
    required this.onStart,
    required this.onStopAndLog,
    required this.onCancel,
  });

  final bool isRunning;
  final double elapsedSeconds;
  final double previewDistanceKm;
  final StormRiskLevel previewRisk;
  final DistanceUnit unit;
  final VoidCallback onStart;
  final VoidCallback onStopAndLog;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;
    final riskFg = palette.foregroundFor(previewRisk);
    final riskBg = palette.containerFor(previewRisk);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navyDeep, Color(0xFF0E4F88)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDeep.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.thunderstorm_rounded, color: AppColors.skySoft, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Flash-to-Bang Timer',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (isRunning || elapsedSeconds > 0)
                StatusBadge(
                  label: previewRisk.shortLabel,
                  foregroundColor: riskFg,
                  backgroundColor: riskBg,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Tap when you see lightning, then again when thunder reaches you.',
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.78),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isRunning
                    ? AppColors.skyBright.withValues(alpha: 0.65)
                    : Colors.white.withValues(alpha: 0.14),
              ),
            ),
            child: Column(
              children: [
                Text(
                  AppFormatters.formatSeconds(elapsedSeconds),
                  style: textTheme.displaySmall?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Estimated distance: ${AppFormatters.formatDistance(previewDistanceKm, unit)}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.skySoft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (!isRunning)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onStart,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.skyBright,
                  foregroundColor: AppColors.navyDeep,
                ),
                icon: const Icon(Icons.flash_on_rounded),
                label: const Text('Saw Lightning — Start'),
              ),
            )
          else
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onStopAndLog,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.navyDeep,
                    ),
                    icon: const Icon(Icons.hearing_rounded),
                    label: const Text('Heard Thunder — Save'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onPrimary.withValues(alpha: 0.85),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('Cancel timer'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
