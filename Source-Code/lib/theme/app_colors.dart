import 'package:material_ui/material_ui.dart';

import '../core/enums/storm_enums.dart';

abstract final class AppColors {
  // Core brand palette: Dark Navy Blue, Sky Blue, Crisp White
  static const Color navyDeep = Color(0xFF07162B);
  static const Color navyPrimary = Color(0xFF0B2545);
  static const Color navySurface = Color(0xFF122C4F);
  static const Color navyCard = Color(0xFF16355E);
  static const Color navyBorder = Color(0xFF234A7C);

  static const Color skyPrimary = Color(0xFF0EA5E9);
  static const Color skyBright = Color(0xFF38BDF8);
  static const Color skySoft = Color(0xFF7DD3FC);
  static const Color skyTintLight = Color(0xFFE0F2FE);
  static const Color skyTintDark = Color(0xFF0F3B63);

  static const Color white = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFF3F8FF);
  static const Color lightBorder = Color(0xFFD6E6F7);
  static const Color lightTextPrimary = Color(0xFF0B2545);
  static const Color lightTextSecondary = Color(0xFF4B6482);

  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF9CC0E4);

  // Compatible alias for ThemeData seed
  static const Color seed = navyPrimary;
  static const Color electricAmber = skyBright;

  // Semantic storm severity tones tuned to blend with navy & sky blue
  static const Color safe = Color(0xFF0284C7);
  static const Color safeContainerLight = Color(0xFFE0F2FE);
  static const Color safeContainerDark = Color(0xFF0D3A5C);

  static const Color caution = Color(0xFFD97706);
  static const Color cautionContainerLight = Color(0xFFFEF3C7);
  static const Color cautionContainerDark = Color(0xFF3B2A0C);

  static const Color danger = Color(0xFFEA580C);
  static const Color dangerContainerLight = Color(0xFFFFEDD5);
  static const Color dangerContainerDark = Color(0xFF3E1E0C);

  static const Color critical = Color(0xFFDC2626);
  static const Color criticalContainerLight = Color(0xFFFEE2E2);
  static const Color criticalContainerDark = Color(0xFF41161C);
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
    required this.skyAccent,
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
  final Color skyAccent;

  static const light = StormRiskPalette(
    safe: AppColors.safe,
    safeContainer: AppColors.safeContainerLight,
    caution: AppColors.caution,
    cautionContainer: AppColors.cautionContainerLight,
    danger: AppColors.danger,
    dangerContainer: AppColors.dangerContainerLight,
    critical: AppColors.critical,
    criticalContainer: AppColors.criticalContainerLight,
    heroStart: AppColors.navyDeep,
    heroEnd: Color(0xFF0E4F88),
    skyAccent: AppColors.skyBright,
  );

  static const dark = StormRiskPalette(
    safe: AppColors.skyBright,
    safeContainer: AppColors.safeContainerDark,
    caution: Color(0xFFFBBF24),
    cautionContainer: AppColors.cautionContainerDark,
    danger: Color(0xFFFB923C),
    dangerContainer: AppColors.dangerContainerDark,
    critical: Color(0xFFF87171),
    criticalContainer: AppColors.criticalContainerDark,
    heroStart: Color(0xFF0A1F3D),
    heroEnd: Color(0xFF0D4E87),
    skyAccent: AppColors.skySoft,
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
    Color? skyAccent,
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
      skyAccent: skyAccent ?? this.skyAccent,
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
      skyAccent: Color.lerp(skyAccent, other.skyAccent, t) ?? skyAccent,
    );
  }
}

extension StormRiskPaletteContext on BuildContext {
  StormRiskPalette get stormColors =>
      Theme.of(this).extension<StormRiskPalette>() ?? StormRiskPalette.light;
}
