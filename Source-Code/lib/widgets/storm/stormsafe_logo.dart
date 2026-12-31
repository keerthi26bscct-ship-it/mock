import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Reusable StormSafe brand emblem featuring a protective shield,
/// stylized storm cloud, and sky-blue/white lightning bolt.
class StormSafeLogo extends StatelessWidget {
  const StormSafeLogo({
    super.key,
    this.size = 96,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          colors: [Color(0xFF0E4F88), AppColors.skyPrimary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColors.skySoft.withValues(alpha: 0.65),
          width: size * 0.022,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.skyBright.withValues(alpha: 0.35),
                  blurRadius: size * 0.32,
                  spreadRadius: size * 0.02,
                  offset: Offset(0, size * 0.08),
                ),
                BoxShadow(
                  color: AppColors.navyDeep.withValues(alpha: 0.5),
                  blurRadius: size * 0.24,
                  offset: Offset(0, size * 0.12),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _StormSafeLogoPainter(),
      ),
    );
  }
}

class _StormSafeLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Protective dark navy inner shield
    final shieldPath = Path()
      ..moveTo(w * 0.5, h * 0.14)
      ..lineTo(w * 0.80, h * 0.26)
      ..quadraticBezierTo(w * 0.81, h * 0.60, w * 0.5, h * 0.86)
      ..quadraticBezierTo(w * 0.19, h * 0.60, w * 0.20, h * 0.26)
      ..close();

    final shieldPaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.navyDeep, AppColors.navyPrimary],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(shieldPath, shieldPaint);

    final shieldBorder = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022;
    canvas.drawPath(shieldPath, shieldBorder);

    // Stylized white storm cloud inside upper shield
    final cloudPaint = Paint()..color = AppColors.white;
    canvas.drawCircle(Offset(w * 0.39, h * 0.43), w * 0.105, cloudPaint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.37), w * 0.125, cloudPaint);
    canvas.drawCircle(Offset(w * 0.61, h * 0.44), w * 0.095, cloudPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.30, h * 0.42, w * 0.70, h * 0.535),
        Radius.circular(w * 0.06),
      ),
      cloudPaint,
    );

    // Crisp sky-blue lightning bolt beneath the cloud
    final boltPath = Path()
      ..moveTo(w * 0.535, h * 0.48)
      ..lineTo(w * 0.425, h * 0.64)
      ..lineTo(w * 0.505, h * 0.64)
      ..lineTo(w * 0.465, h * 0.775)
      ..lineTo(w * 0.59, h * 0.595)
      ..lineTo(w * 0.51, h * 0.595)
      ..close();

    final boltGlow = Paint()
      ..color = AppColors.skyBright.withValues(alpha: 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.03);
    canvas.drawPath(boltPath, boltGlow);

    final boltPaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.white, AppColors.skyBright],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(w * 0.4, h * 0.48, w * 0.2, h * 0.3));
    canvas.drawPath(boltPath, boltPaint);
  }

  @override
  bool shouldRepaint(covariant _StormSafeLogoPainter oldDelegate) => false;
}
