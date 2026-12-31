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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.timer_outlined, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Flash-to-Bang Stopwatch',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tap "Saw Lightning" on the flash, then "Heard Thunder" on the boom.',
                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              AppFormatters.formatSeconds(elapsedSeconds),
              style: textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: isRunning ? colors.primary : colors.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Estimated distance: ${AppFormatters.formatDistance(previewDistanceKm, unit)}',
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            if (!isRunning)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.flash_on),
                  label: const Text('Saw Lightning — Start Timer'),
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
                        backgroundColor: AppColors.electricAmber,
                        foregroundColor: Colors.black87,
                      ),
                      icon: const Icon(Icons.hearing),
                      label: const Text('Heard Thunder — Save Reading'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: onCancel,
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Cancel timer'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
