import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../common/status_badge.dart';

class AllClearCountdownCard extends StatelessWidget {
  const AllClearCountdownCard({
    super.key,
    required this.remainingSeconds,
    required this.isRunning,
    required this.onStartOrReset,
    required this.onPause,
    required this.onResume,
  });

  final int remainingSeconds;
  final bool isRunning;
  final VoidCallback onStartOrReset;
  final VoidCallback onPause;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;
    final isComplete = !isRunning && remainingSeconds == 0;
    final isIdle = !isRunning && remainingSeconds == AppConstants.allClearDurationSeconds;
    final progress = 1.0 - (remainingSeconds / AppConstants.allClearDurationSeconds);

    final badgeLabel = isComplete
        ? 'All Clear'
        : isRunning
            ? 'Shelter Active'
            : isIdle
                ? 'Ready'
                : 'Paused';
    final badgeFg = isComplete ? palette.safe : isRunning ? palette.caution : colors.primary;
    final badgeBg = isComplete
        ? palette.safeContainer
        : isRunning
            ? palette.cautionContainer
            : colors.primaryContainer;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.cloud_sync_rounded, color: badgeFg, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '30-30 All-Clear Timer',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusBadge(
                  label: badgeLabel,
                  foregroundColor: badgeFg,
                  backgroundColor: badgeBg,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  AppFormatters.formatCountdown(remainingSeconds),
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isComplete
                        ? '30 minutes elapsed since the last thunder.'
                        : isRunning
                            ? 'Stay indoors until countdown hits 00:00.'
                            : 'Wait 30 min after the last thunder before going out.',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: isIdle ? 0.0 : progress.clamp(0.0, 1.0),
                minHeight: 10,
                color: isComplete ? palette.safe : colors.secondary,
                backgroundColor: colors.primaryContainer,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (isRunning)
                  OutlinedButton.icon(
                    onPressed: onPause,
                    icon: const Icon(Icons.pause),
                    label: const Text('Pause'),
                  )
                else if (!isComplete && !isIdle)
                  FilledButton.tonalIcon(
                    onPressed: onResume,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Resume'),
                  ),
                FilledButton.tonalIcon(
                  onPressed: onStartOrReset,
                  icon: Icon(isRunning ? Icons.restart_alt : Icons.timer),
                  label: Text(isRunning ? 'Heard New Thunder' : 'Start 30:00'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
