import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

enum OnboardingIllustrationType {
  awareness,
  safety,
  preparedness,
}

/// Custom vector illustrations tailored to each StormSafe onboarding slide
/// using the dark navy blue, sky blue, and crisp white palette.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.type,
    this.size = 240,
  });

  final OnboardingIllustrationType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.skyBright.withValues(alpha: 0.24),
            AppColors.navyPrimary.withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0.0, 0.62, 1.0],
        ),
      ),
      child: Center(
        child: Container(
          width: size * 0.84,
          height: size * 0.84,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            gradient: const LinearGradient(
              colors: [AppColors.navyDeep, Color(0xFF0E4F88)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: AppColors.skySoft.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.navyDeep.withValues(alpha: 0.24),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: CustomPaint(
              painter: switch (type) {
                OnboardingIllustrationType.awareness => _AwarenessPainter(),
                OnboardingIllustrationType.safety => _SafetyPainter(),
                OnboardingIllustrationType.preparedness => _PreparednessPainter(),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _AwarenessPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.55);

    // Concentric sky-blue radar / distance wave rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final factor in [0.22, 0.34, 0.46]) {
      ringPaint.color = AppColors.skySoft.withValues(alpha: 0.46 - factor * 0.7);
      canvas.drawCircle(center, w * factor, ringPaint);
    }

    // Soft glow behind cloud
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.34),
      w * 0.22,
      Paint()..color = AppColors.skyBright.withValues(alpha: 0.20),
    );

    // Rain streaks
    final rainPaint = Paint()
      ..color = AppColors.skySoft.withValues(alpha: 0.45)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (final x in [0.33, 0.44, 0.62, 0.70]) {
      canvas.drawLine(
        Offset(w * x, h * 0.50),
        Offset(w * (x - 0.04), h * 0.60),
        rainPaint,
      );
    }

    // Storm cloud
    final cloudPaint = Paint()..color = AppColors.white;
    canvas.drawCircle(Offset(w * 0.36, h * 0.36), w * 0.125, cloudPaint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.29), w * 0.15, cloudPaint);
    canvas.drawCircle(Offset(w * 0.64, h * 0.37), w * 0.115, cloudPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.25, h * 0.35, w * 0.75, h * 0.48),
        Radius.circular(w * 0.07),
      ),
      cloudPaint,
    );

    // Lightning bolt
    final boltPath = Path()
      ..moveTo(w * 0.54, h * 0.41)
      ..lineTo(w * 0.41, h * 0.60)
      ..lineTo(w * 0.50, h * 0.60)
      ..lineTo(w * 0.45, h * 0.79)
      ..lineTo(w * 0.60, h * 0.55)
      ..lineTo(w * 0.51, h * 0.55)
      ..close();

    canvas.drawPath(
      boltPath,
      Paint()
        ..color = AppColors.skyBright.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      boltPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.white, AppColors.skyBright],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.4, h * 0.4, w * 0.2, h * 0.4)),
    );

    // Horizon dots
    final dotPaint = Paint()..color = AppColors.skyBright;
    canvas.drawCircle(Offset(w * 0.22, h * 0.69), 4, dotPaint);
    canvas.drawCircle(Offset(w * 0.78, h * 0.31), 3.5, dotPaint..color = AppColors.white.withValues(alpha: 0.8));
  }

  @override
  bool shouldRepaint(covariant _AwarenessPainter oldDelegate) => false;
}

class _SafetyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Gentle slanted raindrops deflected outside the shield
    final rainPaint = Paint()
      ..color = AppColors.skySoft.withValues(alpha: 0.35)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final externalDrops = <Offset>[
      Offset(w * 0.16, h * 0.22),
      Offset(w * 0.24, h * 0.14),
      Offset(w * 0.82, h * 0.20),
      Offset(w * 0.88, h * 0.34),
      Offset(w * 0.14, h * 0.48),
      Offset(w * 0.86, h * 0.54),
    ];
    for (final p in externalDrops) {
      canvas.drawLine(p, Offset(p.dx - 7, p.dy + 16), rainPaint);
    }

    // Protective outer shield halo
    final shieldPath = Path()
      ..moveTo(w * 0.5, h * 0.14)
      ..lineTo(w * 0.80, h * 0.26)
      ..quadraticBezierTo(w * 0.82, h * 0.61, w * 0.5, h * 0.86)
      ..quadraticBezierTo(w * 0.18, h * 0.61, w * 0.20, h * 0.26)
      ..close();

    canvas.drawPath(
      shieldPath,
      Paint()
        ..color = AppColors.skyBright.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawPath(
      shieldPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF15538C), AppColors.navyDeep],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawPath(
      shieldPath,
      Paint()
        ..color = AppColors.skySoft.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    // Safe enclosed house silhouette inside shield
    final roof = Path()
      ..moveTo(w * 0.5, h * 0.33)
      ..lineTo(w * 0.32, h * 0.48)
      ..lineTo(w * 0.68, h * 0.48)
      ..close();
    canvas.drawPath(roof, Paint()..color = AppColors.skyBright);

    final houseBody = RRect.fromRectAndCorners(
      Rect.fromLTRB(w * 0.36, h * 0.47, w * 0.64, h * 0.69),
      bottomLeft: const Radius.circular(8),
      bottomRight: const Radius.circular(8),
    );
    canvas.drawRRect(houseBody, Paint()..color = AppColors.white);

    // Warm navy doorway & glowing sky windows
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(w * 0.46, h * 0.57, w * 0.54, h * 0.69),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      ),
      Paint()..color = AppColors.navyPrimary,
    );

    final windowPaint = Paint()..color = AppColors.skySoft;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.39, h * 0.51, w * 0.445, h * 0.56),
        const Radius.circular(3),
      ),
      windowPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.555, h * 0.51, w * 0.61, h * 0.56),
        const Radius.circular(3),
      ),
      windowPaint,
    );

    // Small safety checkmark badge at top of shield
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.25),
      w * 0.065,
      Paint()..color = AppColors.white,
    );
    final check = Path()
      ..moveTo(w * 0.47, h * 0.25)
      ..lineTo(w * 0.493, h * 0.273)
      ..lineTo(w * 0.533, h * 0.228);
    canvas.drawPath(
      check,
      Paint()
        ..color = AppColors.skyPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SafetyPainter oldDelegate) => false;
}

class _PreparednessPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // SOS signal arcs radiating in the background
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i <= 2; i++) {
      arcPaint.color = AppColors.skySoft.withValues(alpha: 0.45 - i * 0.14);
      final rect = Rect.fromCircle(
        center: Offset(w * 0.72, h * 0.28),
        radius: w * (0.08 + i * 0.07),
      );
      canvas.drawArc(rect, -2.5, 2.0, false, arcPaint);
    }

    // Flashlight beam cone on upper left
    final beam = Path()
      ..moveTo(w * 0.27, h * 0.34)
      ..lineTo(w * 0.12, h * 0.17)
      ..lineTo(w * 0.38, h * 0.14)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          colors: [
            AppColors.skySoft.withValues(alpha: 0.42),
            Colors.transparent,
          ],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ).createShader(Rect.fromLTWH(0, h * 0.12, w * 0.45, h * 0.28)),
    );

    // Emergency kit handle
    final handle = RRect.fromRectAndCorners(
      Rect.fromLTRB(w * 0.39, h * 0.30, w * 0.61, h * 0.42),
      topLeft: const Radius.circular(14),
      topRight: const Radius.circular(14),
    );
    canvas.drawRRect(
      handle,
      Paint()
        ..color = AppColors.skySoft
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0,
    );

    // Main rounded white emergency kit box
    final kitBox = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.21, h * 0.38, w * 0.79, h * 0.78),
      const Radius.circular(24),
    );
    canvas.drawRRect(
      kitBox,
      Paint()
        ..color = AppColors.skyBright.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawRRect(kitBox, Paint()..color = AppColors.white);

    // Subtle navy stripe band across kit
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.21, h * 0.38, w * 0.79, h * 0.47),
        const Radius.circular(18),
      ),
      Paint()..color = AppColors.skyTintLight,
    );

    // Sky-blue circular medical/safety cross emblem
    final crossCenter = Offset(w * 0.5, h * 0.60);
    canvas.drawCircle(crossCenter, w * 0.125, Paint()..color = AppColors.skyPrimary);

    final crossPaint = Paint()..color = AppColors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: crossCenter, width: w * 0.13, height: w * 0.044),
        const Radius.circular(5),
      ),
      crossPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: crossCenter, width: w * 0.044, height: w * 0.13),
        const Radius.circular(5),
      ),
      crossPaint,
    );

    // Floating water drop & signal dot accents
    final dropPath = Path()
      ..moveTo(w * 0.72, h * 0.20)
      ..quadraticBezierTo(w * 0.79, h * 0.29, w * 0.72, h * 0.33)
      ..quadraticBezierTo(w * 0.65, h * 0.29, w * 0.72, h * 0.20)
      ..close();
    canvas.drawPath(dropPath, Paint()..color = AppColors.skyBright);

    // Tiny flashlight icon on top-left corner
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.22, h * 0.31, w * 0.32, h * 0.36),
        const Radius.circular(5),
      ),
      Paint()..color = AppColors.skySoft,
    );
  }

  @override
  bool shouldRepaint(covariant _PreparednessPainter oldDelegate) => false;
}
