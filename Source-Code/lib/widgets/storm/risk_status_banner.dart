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
    final accent = switch (status.riskLevel) {
      StormRiskLevel.safe => AppColors.skySoft,
      StormRiskLevel.caution => const Color(0xFFFCD34D),
      StormRiskLevel.danger => const Color(0xFFFDBA74),
      StormRiskLevel.critical => const Color(0xFFFCA5A5),
    };

    final gradientColors = switch (status.riskLevel) {
      StormRiskLevel.safe => const [AppColors.navyDeep, Color(0xFF0E4F88), Color(0xFF0EA5E9)],
      StormRiskLevel.caution => const [AppColors.navyDeep, Color(0xFF144272), Color(0xFF92400E)],
      StormRiskLevel.danger => const [AppColors.navyDeep, Color(0xFF1A3A63), Color(0xFF9A3412)],
      StormRiskLevel.critical => const [AppColors.navyDeep, Color(0xFF2B2142), Color(0xFF991B1B)],
    };

    final weatherIcon = switch (status.riskLevel) {
      StormRiskLevel.safe => Icons.cloud_done_rounded,
      StormRiskLevel.caution => Icons.cloud_rounded,
      StormRiskLevel.danger => Icons.thunderstorm_rounded,
      StormRiskLevel.critical => Icons.bolt_rounded,
    };

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDeep.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _WeatherBackdropPainter()),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: accent.withValues(alpha: 0.55)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(weatherIcon, size: 15, color: accent),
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
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          weatherIcon,
                          size: 26,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (status.hasActiveReading) ...[
                    Text(
                      AppFormatters.formatDistance(status.latestDistanceKm!, unit),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    status.riskLevel.headline,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    status.riskLevel.guidance,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.84),
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: onTrackNow,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.navyDeep,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                        ),
                        icon: const Icon(Icons.thunderstorm_rounded, size: 19),
                        label: const Text('Track Lightning'),
                      ),
                      if (status.trend != StormTrend.unknown)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                status.trend == StormTrend.approaching
                                    ? Icons.south_east_rounded
                                    : status.trend == StormTrend.receding
                                        ? Icons.north_east_rounded
                                        : Icons.east_rounded,
                                size: 16,
                                color: AppColors.skySoft,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                status.trend.label,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.water_drop_outlined, size: 15, color: AppColors.skySoft),
                              SizedBox(width: 5),
                              Text(
                                'Offline Ready',
                                style: TextStyle(
                                  color: AppColors.white,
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
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherBackdropPainter extends CustomPainter {
  const _WeatherBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = AppColors.skyBright.withValues(alpha: 0.16);
    canvas.drawCircle(Offset(size.width * 0.92, size.height * 0.12), 78, glowPaint);

    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(Offset(size.width * 0.84, size.height * 0.28), 46, cloudPaint);
    canvas.drawCircle(Offset(size.width * 0.72, size.height * 0.34), 34, cloudPaint);
    canvas.drawCircle(Offset(size.width * 0.96, size.height * 0.36), 36, cloudPaint);

    final rainPaint = Paint()
      ..color = AppColors.skySoft.withValues(alpha: 0.18)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final drops = <Offset>[
      Offset(size.width * 0.70, size.height * 0.56),
      Offset(size.width * 0.78, size.height * 0.62),
      Offset(size.width * 0.86, size.height * 0.54),
      Offset(size.width * 0.93, size.height * 0.66),
    ];
    for (final start in drops) {
      canvas.drawLine(start, Offset(start.dx - 7, start.dy + 16), rainPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherBackdropPainter oldDelegate) => false;
}
