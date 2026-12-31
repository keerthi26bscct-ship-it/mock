import 'package:material_ui/material_ui.dart';

import '../../core/enums/storm_enums.dart';
import '../../models/lightning_reading.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';

class DistanceTrendChart extends StatelessWidget {
  const DistanceTrendChart({
    super.key,
    required this.readings,
    required this.unit,
    required this.trend,
  });

  /// Expects newest-first readings.
  final List<LightningReading> readings;
  final DistanceUnit unit;
  final StormTrend trend;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;
    final plotted = readings.take(8).toList().reversed.toList();

    final trendColor = switch (trend) {
      StormTrend.approaching => palette.critical,
      StormTrend.receding => palette.safe,
      StormTrend.steady => palette.caution,
      StormTrend.unknown => colors.onSurfaceVariant,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart, size: 20, color: trendColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Storm Distance Trend',
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  trend.label,
                  style: textTheme.labelMedium?.copyWith(
                    color: trendColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              trend.description,
              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            if (plotted.length < 2)
              Container(
                height: 110,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Log at least 2 readings to plot approach trend.',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              )
            else
              SizedBox(
                height: 130,
                width: double.infinity,
                child: CustomPaint(
                  painter: _TrendPainter(
                    readings: plotted,
                    lineColor: trendColor,
                    gridColor: colors.outlineVariant.withValues(alpha: 0.45),
                    dotBorderColor: Theme.of(context).cardColor,
                    dangerThresholdKm: 10.29,
                    dangerLineColor: palette.danger.withValues(alpha: 0.55),
                  ),
                ),
              ),
            if (plotted.length >= 2) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Oldest: ${AppFormatters.formatDistance(plotted.first.distanceKm, unit)}',
                    style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  Text(
                    'Latest: ${AppFormatters.formatDistance(plotted.last.distanceKm, unit)}',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.readings,
    required this.lineColor,
    required this.gridColor,
    required this.dotBorderColor,
    required this.dangerThresholdKm,
    required this.dangerLineColor,
  });

  final List<LightningReading> readings;
  final Color lineColor;
  final Color gridColor;
  final Color dotBorderColor;
  final double dangerThresholdKm;
  final Color dangerLineColor;

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padY = 12.0;
    final chartW = size.width - padX * 2;
    final chartH = size.height - padY * 2;

    double maxDist = dangerThresholdKm;
    for (final r in readings) {
      if (r.distanceKm > maxDist) maxDist = r.distanceKm;
    }
    maxDist = (maxDist * 1.15).clamp(5.0, 200.0);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (var i = 0; i <= 2; i++) {
      final y = padY + (chartH / 2) * i;
      canvas.drawLine(Offset(padX, y), Offset(size.width - padX, y), gridPaint);
    }

    // 30-second (10.3 km) danger zone line
    final dangerY = padY + chartH * (1 - (dangerThresholdKm / maxDist).clamp(0.0, 1.0));
    final dangerPaint = Paint()
      ..color = dangerLineColor
      ..strokeWidth = 1.2;
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    var startX = padX;
    while (startX < size.width - padX) {
      final endX = (startX + dashWidth).clamp(padX, size.width - padX);
      canvas.drawLine(Offset(startX, dangerY), Offset(endX, dangerY), dangerPaint);
      startX += dashWidth + dashSpace;
    }

    final points = <Offset>[];
    for (var i = 0; i < readings.length; i++) {
      final x = padX + (chartW * i / (readings.length - 1));
      final normalized = (readings[i].distanceKm / maxDist).clamp(0.0, 1.0);
      final y = padY + chartH * (1 - normalized);
      points.add(Offset(x, y));
    }

    final fillPath = Path()..moveTo(points.first.dx, size.height - padY);
    for (final pt in points) {
      fillPath.lineTo(pt.dx, pt.dy);
    }
    fillPath.lineTo(points.last.dx, size.height - padY);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, padY, size.width, chartH));
    canvas.drawPath(fillPath, fillPaint);

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, linePaint);

    final dotFill = Paint()..color = lineColor;
    final dotBorder = Paint()..color = dotBorderColor;
    for (final pt in points) {
      canvas.drawCircle(pt, 5.5, dotBorder);
      canvas.drawCircle(pt, 3.8, dotFill);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    return oldDelegate.readings != readings ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}
