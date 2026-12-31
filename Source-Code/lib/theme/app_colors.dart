import 'package:material_ui/material_ui.dart';

import '../core/enums/storm_enums.dart';

abstract final class AppColors {
  static const Color seed = Color(0xFF0F4C81); // Deep Storm Navy
  static const Color electricAmber = Color(0xFFF59E0B); // Lightning Alert Amber
  static const Color lightBackground = Color(0xFFF3F6FA);
  static const Color darkBackground = Color(0xFF0B1420);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color darkSurface = Color(0xFF132030);

  static const Color safe = Color(0xFF15803D);
  static const Color safeContainerLight = Color(0xFFDCFCE7);
  static const Color safeContainerDark = Color(0xFF143523);

  static const Color caution = Color(0xFFB45309);
  static const Color cautionContainerLight = Color(0xFFFEF3C7);
  static const Color cautionContainerDark = Color(0xFF3A280A);

  static const Color danger = Color(0xFFC2410C);
  static const Color dangerContainerLight = Color(0xFFFFEDD5);
  static const Color dangerContainerDark = Color(0xFF3D1A0B);

  static const Color critical = Color(0xFFB91C1C);
  static const Color criticalContainerLight = Color(0xFFFEE2E2);
  static const Color criticalContainerDark = Color(0xFF3F1317);
}

@immutable
class StormRiskPalette extends ThemeExtension<StormRiskPalette> {
  const StormRiskPalette({
    required this.safe,
    required this.safeContainer,
    required this.caution,
    required this.cautionContainer,
    required this.danger,
    required this.dangerContainer,
    required this.critical,
    required this.criticalContainer,
    required this.heroStart,
    required this.heroEnd,
  });

  final Color safe;
  final Color safeContainer;
  final Color caution;
  final Color cautionContainer;
  final Color danger;
  final Color dangerContainer;
  final Color critical;
  final Color criticalContainer;
  final Color heroStart;
  final Color heroEnd;

  static const light = StormRiskPalette(
    safe: AppColors.safe,
    safeContainer: AppColors.safeContainerLight,
    caution: AppColors.caution,
    cautionContainer: AppColors.cautionContainerLight,
    danger: AppColors.danger,
    dangerContainer: AppColors.dangerContainerLight,
    critical: AppColors.critical,
    criticalContainer: AppColors.criticalContainerLight,
    heroStart: Color(0xFF0B355C),
    heroEnd: Color(0xFF1D6299),
  );

  static const dark = StormRiskPalette(
    safe: Color(0xFF4ADE80),
    safeContainer: AppColors.safeContainerDark,
    caution: Color(0xFFFBBF24),
    cautionContainer: AppColors.cautionContainerDark,
    danger: Color(0xFFFB923C),
    dangerContainer: AppColors.dangerContainerDark,
    critical: Color(0xFFF87171),
    criticalContainer: AppColors.criticalContainerDark,
    heroStart: Color(0xFF0F2C4C),
    heroEnd: Color(0xFF1B4F7A),
  );

  Color foregroundFor(StormRiskLevel level) => switch (level) {
        StormRiskLevel.safe => safe,
        StormRiskLevel.caution => caution,
        StormRiskLevel.danger => danger,
        StormRiskLevel.critical => critical,
      };

  Color containerFor(StormRiskLevel level) => switch (level) {
        StormRiskLevel.safe => safeContainer,
        StormRiskLevel.caution => cautionContainer,
        StormRiskLevel.danger => dangerContainer,
        StormRiskLevel.critical => criticalContainer,
      };

  @override
  StormRiskPalette copyWith({
    Color? safe,
    Color? safeContainer,
    Color? caution,
    Color? cautionContainer,
    Color? danger,
    Color? dangerContainer,
    Color? critical,
    Color? criticalContainer,
    Color? heroStart,
    Color? heroEnd,
  }) {
    return StormRiskPalette(
      safe: safe ?? this.safe,
      safeContainer: safeContainer ?? this.safeContainer,
      caution: caution ?? this.caution,
      cautionContainer: cautionContainer ?? this.cautionContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      critical: critical ?? this.critical,
      criticalContainer: criticalContainer ?? this.criticalContainer,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  StormRiskPalette lerp(ThemeExtension<StormRiskPalette>? other, double t) {
    if (other is! StormRiskPalette) return this;
    return StormRiskPalette(
      safe: Color.lerp(safe, other.safe, t) ?? safe,
      safeContainer: Color.lerp(safeContainer, other.safeContainer, t) ?? safeContainer,
      caution: Color.lerp(caution, other.caution, t) ?? caution,
      cautionContainer: Color.lerp(cautionContainer, other.cautionContainer, t) ?? cautionContainer,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t) ?? dangerContainer,
      critical: Color.lerp(critical, other.critical, t) ?? critical,
      criticalContainer: Color.lerp(criticalContainer, other.criticalContainer, t) ?? criticalContainer,
      heroStart: Color.lerp(heroStart, other.heroStart, t) ?? heroStart,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t) ?? heroEnd,
    );
  }
}

extension StormRiskPaletteContext on BuildContext {
  StormRiskPalette get stormColors =>
      Theme.of(this).extension<StormRiskPalette>() ?? StormRiskPalette.light;
}
