import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/onboarding/onboarding_illustration.dart';

class _RiskItem {
  const _RiskItem({
    required this.icon,
    required this.title,
    required this.summary,
    required this.levelLabel,
    required this.isHigh,
  });

  final IconData icon;
  final String title;
  final String summary;
  final String levelLabel;
  final bool isHigh;
}

class _FormationStep {
  const _FormationStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.detail,
  });

  final String number;
  final IconData icon;
  final String title;
  final String detail;
}

/// Educational Thunderstorm Awareness screen written in simple, everyday language.
class AwarenessScreen extends StatelessWidget {
  const AwarenessScreen({super.key});

  static const List<_FormationStep> _formationSteps = [
    _FormationStep(
      number: '1',
      icon: Icons.wb_sunny_rounded,
      title: 'Warm Air Rises',
      detail: 'The sun warms the ground, sending moist warm air drifting upward into the sky.',
    ),
    _FormationStep(
      number: '2',
      icon: Icons.cloud_rounded,
      title: 'Tall Storm Clouds Form',
      detail: 'Rising moisture cools and turns into dark, towering rain clouds full of droplets and ice.',
    ),
    _FormationStep(
      number: '3',
      icon: Icons.thunderstorm_rounded,
      title: 'Rain, Wind & Thunder Arrive',
      detail: 'Heavy rain and cool downdrafts fall back to Earth, creating gusts, lightning, and thunder.',
    ),
  ];

  static const List<_RiskItem> _commonRisks = [
    _RiskItem(
      icon: Icons.bolt_rounded,
      title: 'Lightning Strikes',
      summary: 'Lightning can strike up to 15 km (10 mi) away from rain, especially in open areas and near water.',
      levelLabel: 'High Risk',
      isHigh: true,
    ),
    _RiskItem(
      icon: Icons.flood_rounded,
      title: 'Flash Flooding',
      summary: 'Heavy rain in a short time can flood roads and low ground very quickly. Never walk or drive through water.',
      levelLabel: 'High Risk',
      isHigh: true,
    ),
    _RiskItem(
      icon: Icons.air_rounded,
      title: 'Strong Winds & Debris',
      summary: 'Sudden gusts can knock over outdoor furniture, signboards, roofs, and weak tree branches.',
      levelLabel: 'Moderate',
      isHigh: false,
    ),
    _RiskItem(
      icon: Icons.electric_bolt_rounded,
      title: 'Downed Power Lines',
      summary: 'Fallen cables may still carry deadly electricity even if they are quiet or not sparking.',
      levelLabel: 'High Risk',
      isHigh: true,
    ),
    _RiskItem(
      icon: Icons.power_off_rounded,
      title: 'Power Outages & Surges',
      summary: 'Sudden lightning surges can damage electronics and cause temporary blackouts at home.',
      levelLabel: 'Common',
      isHigh: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.menu_book_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Thunderstorm Awareness',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Hero introduction card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyDeep, Color(0xFF0E4F88), AppColors.skyPrimary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navyDeep.withValues(alpha: 0.2),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const OnboardingIllustration(
                  type: OnboardingIllustrationType.awareness,
                  size: 164,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Understanding Thunderstorms',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'A thunderstorm is a rainstorm with lightning and thunder. Knowing how it works helps you stay calm and make safe choices fast.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13.5,
                    height: 1.48,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Section 1: What Are Thunderstorms?
          const AppSectionHeader(title: 'What Are Thunderstorms?'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Every thunderstorm starts in three simple steps:',
                    style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(_formationSteps.length, (index) {
                    final step = _formationSteps[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: index == _formationSteps.length - 1 ? 0 : 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(step.icon, color: AppColors.skyPrimary, size: 21),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${step.number}. ${step.title}',
                                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  step.detail,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Section 2: Why Lightning Occurs
          const AppSectionHeader(title: 'Why Does Lightning Happen?'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.flash_on_rounded,
                          color: AppColors.skyPrimary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Think of a Giant Static Spark',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Inside a storm cloud, tiny ice crystals and water drops bump into each other nonstop. Just like rubbing a balloon on hair, this builds up electricity — positive (+) charges at the top and negative (−) charges at the bottom.',
                    style: textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'When the charge gets too strong, it jumps through the air as a bright flash: lightning!',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Charge separation mini visual pills
                  Row(
                    children: [
                      Expanded(
                        child: _ChargeBox(
                          symbol: '+',
                          label: 'Top of Cloud',
                          sublabel: 'Light ice crystals',
                          color: AppColors.skyPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ChargeBox(
                          symbol: '−',
                          label: 'Bottom of Cloud',
                          sublabel: 'Heavy drops & ice',
                          color: AppColors.navyPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.hearing_rounded, color: colors.secondary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Why thunder comes later: Light travels much faster than sound. Count the seconds between flash and boom, then divide by 3 to estimate distance in kilometers.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onPrimaryContainer,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Section 3: Common Risks
          const AppSectionHeader(title: 'Common Risks to Watch For'),
          const SizedBox(height: 8),
          ..._commonRisks.map(
            (risk) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: risk.isHigh
                              ? palette.dangerContainer
                              : colors.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          risk.icon,
                          color: risk.isHigh ? palette.danger : AppColors.skyPrimary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    risk.title,
                                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                StatusBadge(
                                  label: risk.levelLabel,
                                  foregroundColor: risk.isHigh
                                      ? palette.danger
                                      : colors.secondary,
                                  backgroundColor: risk.isHigh
                                      ? palette.dangerContainer
                                      : colors.primaryContainer,
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              risk.summary,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.42,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Section 4: Important Safety Information
          const AppSectionHeader(title: 'Important Safety Information'),
          const SizedBox(height: 8),
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.shield_rounded, color: colors.secondary, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '4 Golden Rules to Remember',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const _GoldenRuleLine(
                    text: 'When thunder roars, go indoors. A sturdy closed building or hard-top metal car is safest.',
                  ),
                  const _GoldenRuleLine(
                    text: 'Follow the 30-30 Rule: Wait 30 minutes after the last thunder before going back outside.',
                  ),
                  const _GoldenRuleLine(
                    text: 'Inside the house, stay away from windows, running water, sinks, and plugged-in electronics.',
                  ),
                  const _GoldenRuleLine(
                    text: 'Turn around, don’t drown: Never walk or drive across flooded streets or near downed wires.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppConstants.disclaimer,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
          ],
        ),
      ),
    );
  }
}

class _ChargeBox extends StatelessWidget {
  const _ChargeBox({
    required this.symbol,
    required this.label,
    required this.sublabel,
    required this.color,
  });

  final String symbol;
  final String label;
  final String sublabel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Text(
              symbol,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  sublabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldenRuleLine extends StatelessWidget {
  const _GoldenRuleLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: colors.secondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onPrimaryContainer,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
