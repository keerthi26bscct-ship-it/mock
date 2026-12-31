import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Animated vector thunderstorm illustration featuring layered storm clouds,
/// falling sky-blue rain streaks, subtle lightning flashes, and a calm navy horizon.
class ThunderstormIllustration extends StatelessWidget {
  const ThunderstormIllustration({
    super.key,
    required this.progress,
  });

  /// Normalized animation loop value in [0.0, 1.0].
  final double progress;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ThunderstormPainter(progress: progress),
      size: Size.infinite,
    );
  }
}

class _ThunderstormPainter extends CustomPainter {
  _ThunderstormPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Gentle lightning flash peaks twice during the loop
    final flashA = _pulse(progress, center: 0.24, width: 0.055);
    final flashB = _pulse(progress, center: 0.68, width: 0.045);
    final flash = (flashA + flashB).clamp(0.0, 1.0);

    // Subtle atmospheric sky glow near upper center
    final glowRect = Rect.fromCircle(
      center: Offset(w * 0.5, h * 0.24),
      radius: w * 0.58,
    );
    final skyGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.skyBright.withValues(alpha: 0.16 + flash * 0.22),
          AppColors.skyPrimary.withValues(alpha: 0.05 + flash * 0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(glowRect);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyGlowPaint);

    // Ambient distant clouds (soft navy-blue silhouettes)
    final backCloudPaint = Paint()
      ..color = const Color(0xFF143866).withValues(alpha: 0.65);
    _drawCloudBank(canvas, w, h * 0.15, backCloudPaint, scale: 1.15);

    // Foreground storm cloud bank
    final frontCloudPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF1E4C80).withValues(alpha: 0.85 + flash * 0.1),
          AppColors.navyPrimary.withValues(alpha: 0.92),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.30));
    _drawCloudBank(canvas, w, h * 0.18, frontCloudPaint, scale: 1.0);

    // Subtle falling sky-blue rain streaks
    final rainPaint = Paint()
      ..color = AppColors.skySoft.withValues(alpha: 0.22)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    const dropCount = 26;
    for (var i = 0; i < dropCount; i++) {
      final col = (i * 0.073 + 0.04) % 1.0;
      final rowOffset = ((i * 0.193) + progress * 1.4) % 1.0;
      final startX = w * col;
      final startY = h * (0.21 + rowOffset * 0.64);
      final length = 14.0 + (i % 4) * 5.0;
      rainPaint.color = AppColors.skySoft.withValues(
        alpha: (0.10 + (i % 3) * 0.06) * (1.0 - (rowOffset - 0.5).abs() * 0.7),
      );
      canvas.drawLine(
        Offset(startX, startY),
        Offset(startX - length * 0.32, startY + length),
        rainPaint,
      );
    }

    // Main jagged lightning bolt (illuminates sharply on flash pulses)
    final mainBoltOpacity = (0.20 + flash * 0.80).clamp(0.0, 1.0);
    final boltPath = Path()
      ..moveTo(w * 0.56, h * 0.19)
      ..lineTo(w * 0.49, h * 0.30)
      ..lineTo(w * 0.54, h * 0.31)
      ..lineTo(w * 0.46, h * 0.46)
      ..lineTo(w * 0.51, h * 0.34)
      ..lineTo(w * 0.45, h * 0.33)
      ..close();

    final boltHalo = Paint()
      ..color = AppColors.skyBright.withValues(alpha: mainBoltOpacity * 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawPath(boltPath, boltHalo);

    final boltCore = Paint()
      ..color = Colors.white.withValues(alpha: mainBoltOpacity * 0.92);
    canvas.drawPath(boltPath, boltCore);

    // Secondary distant fork on the left side
    final sideBoltOpacity = (0.08 + flashB * 0.72).clamp(0.0, 1.0);
    final sideBolt = Path()
      ..moveTo(w * 0.22, h * 0.21)
      ..lineTo(w * 0.19, h * 0.29)
      ..lineTo(w * 0.23, h * 0.295)
      ..lineTo(w * 0.17, h * 0.39);
    final sideStroke = Paint()
      ..color = AppColors.skySoft.withValues(alpha: sideBoltOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(sideBolt, sideStroke);

    // Calm layered deep-navy mountain/horizon silhouettes at the bottom
    final farHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.85)
      ..quadraticBezierTo(w * 0.26, h * 0.78, w * 0.55, h * 0.84)
      ..quadraticBezierTo(w * 0.80, h * 0.89, w, h * 0.80)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      farHill,
      Paint()..color = const Color(0xFF0E2A50).withValues(alpha: 0.78),
    );

    final nearHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.90)
      ..quadraticBezierTo(w * 0.32, h * 0.86, w * 0.62, h * 0.91)
      ..quadraticBezierTo(w * 0.86, h * 0.95, w, h * 0.87)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(nearHill, Paint()..color = AppColors.navyDeep);
  }

  void _drawCloudBank(
    Canvas canvas,
    double width,
    double baseY,
    Paint paint, {
    required double scale,
  }) {
    final puffs = <List<double>>[
      [0.06, 0.0, 0.13],
      [0.20, -0.025, 0.155],
      [0.36, -0.01, 0.14],
      [0.52, -0.035, 0.17],
      [0.69, -0.012, 0.145],
      [0.84, -0.028, 0.16],
      [0.97, 0.0, 0.135],
    ];
    for (final puff in puffs) {
      canvas.drawCircle(
        Offset(width * puff[0], baseY + width * puff[1]),
        width * puff[2] * scale,
        paint,
      );
    }
    canvas.drawRect(
      Rect.fromLTRB(0, 0, width, baseY + width * 0.02),
      paint,
    );
  }

  double _pulse(double value, {required double center, required double width}) {
    final distance = (value - center).abs();
    if (distance >= width) return 0.0;
    final normalized = 1.0 - (distance / width);
    return normalized * normalized;
  }

  @override
  bool shouldRepaint(covariant _ThunderstormPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
