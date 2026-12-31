import 'package:material_ui/material_ui.dart';

import '../../core/enums/storm_enums.dart';
import '../../models/lightning_reading.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../common/status_badge.dart';

class ReadingListTile extends StatelessWidget {
  const ReadingListTile({
    super.key,
    required this.reading,
    required this.unit,
    this.onDelete,
  });

  final LightningReading reading;
  final DistanceUnit unit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;
    final fg = palette.foregroundFor(reading.riskLevel);
    final bg = palette.containerFor(reading.riskLevel);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(Icons.thunderstorm_rounded, color: fg, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        AppFormatters.formatDistance(reading.distanceKm, unit),
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: reading.riskLevel.shortLabel,
                        foregroundColor: fg,
                        backgroundColor: bg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Delay: ${AppFormatters.formatSeconds(reading.delaySeconds)}  •  '
                    '${AppFormatters.formatClockTime(reading.recordedAt)} '
                    '(${AppFormatters.formatRelativeTime(reading.recordedAt)})',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  if (reading.note != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      reading.note!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                    ),
                  ],
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                tooltip: 'Delete reading',
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline, color: colors.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}
