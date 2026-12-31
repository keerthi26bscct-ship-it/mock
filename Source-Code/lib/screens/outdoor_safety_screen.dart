import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/onboarding/onboarding_illustration.dart';

class _OutdoorStepItem {
  const _OutdoorStepItem({
    required this.step,
    required this.icon,
    required this.title,
    required this.description,
    required this.tag,
  });

  final String step;
  final IconData icon;
  final String title;
  final String description;
  final String tag;
}

class _UnsafeSpotItem {
  const _UnsafeSpotItem({
    required this.icon,
    required this.label,
    required this.reason,
  });

  final IconData icon;
  final String label;
  final String reason;
}

class _OutdoorComparison {
  const _OutdoorComparison({
    required this.avoid,
    required this.saferChoice,
  });

  final String avoid;
  final String saferChoice;
}

/// Comprehensive Outdoor Thunderstorm Safety Guide explaining step-by-step
/// actions when caught outside, unsafe spots, safer choices, and actions to avoid.
class OutdoorSafetyScreen extends StatelessWidget {
  const OutdoorSafetyScreen({super.key});

  static const Color _safeGreenLight = Color(0xFF15803D);
  static const Color _safeGreenBgLight = Color(0xFFDCFCE7);
  static const Color _safeGreenDark = Color(0xFF4ADE80);
  static const Color _safeGreenBgDark = Color(0xFF143523);

  static const Color _dangerRedLight = Color(0xFFB91C1C);
  static const Color _dangerRedBgLight = Color(0xFFFEE2E2);
  static const Color _dangerRedDark = Color(0xFFF87171);
  static const Color _dangerRedBgDark = Color(0xFF3F1317);

  static const List<_OutdoorStepItem> _steps = [
    _OutdoorStepItem(
      step: '1',
      icon: Icons.home_rounded,
      title: 'Head to Sturdy Shelter',
      description:
          'Move right away toward a fully enclosed building with walls and a roof, or a hard-top metal vehicle with all windows closed.',
      tag: 'Top Priority',
    ),
    _OutdoorStepItem(
      step: '2',
      icon: Icons.terrain_rounded,
      title: 'Get Off High Ground',
      description:
          'Quickly leave hills, rooftops, ridges, and open fields so you are not the tallest point in the area.',
      tag: 'Elevation',
    ),
    _OutdoorStepItem(
      step: '3',
      icon: Icons.water_rounded,
      title: 'Exit Water Immediately',
      description:
          'Step away from beaches, pools, lakes, rivers, and wet docks — water carries lightning current across wide areas.',
      tag: 'Water Risk',
    ),
    _OutdoorStepItem(
      step: '4',
      icon: Icons.groups_rounded,
      title: 'Spread Out in a Group',
      description:
          'If you are with others, stay at least 15 meters (50 feet) apart so a single strike cannot injure everyone together.',
      tag: 'Group Safety',
    ),
    _OutdoorStepItem(
      step: '5',
      icon: Icons.shield_rounded,
      title: 'Use a Last-Resort Low Crouch',
      description:
          'If completely trapped and a strike feels imminent, crouch low on the balls of your feet with heels touching, tuck your head, and cover your ears.',
      tag: 'Last Resort',
    ),
  ];

  static const List<_UnsafeSpotItem> _unsafeSpots = [
    _UnsafeSpotItem(
      icon: Icons.park_rounded,
      label: 'Tall Trees',
      reason: 'High strike & fall risk',
    ),
    _UnsafeSpotItem(
      icon: Icons.landscape_rounded,
      label: 'Open Fields',
      reason: 'You are the tallest point',
    ),
    _UnsafeSpotItem(
      icon: Icons.holiday_village_rounded,
      label: 'Tents & Gazebos',
      reason: 'Zero lightning protection',
    ),
    _UnsafeSpotItem(
      icon: Icons.pool_rounded,
      label: 'Water & Shores',
      reason: 'Conducts electricity fast',
    ),
    _UnsafeSpotItem(
      icon: Icons.fence_rounded,
      label: 'Metal Fences',
      reason: 'Carries strikes far',
    ),
    _UnsafeSpotItem(
      icon: Icons.electric_bike_rounded,
      label: 'Bikes & Carts',
      reason: 'Exposed metal frames',
    ),
  ];

  static const List<_OutdoorComparison> _comparisons = [
    _OutdoorComparison(
      avoid: 'Sheltering under an isolated tall tree',
      saferChoice: 'Move to a closed building, or a low area near short uniform trees',
    ),
    _OutdoorComparison(
      avoid: 'Lying flat on the ground during lightning',
      saferChoice: 'Crouch low on the balls of your feet to reduce ground contact',
    ),
    _OutdoorComparison(
      avoid: 'Hiding inside a tent, pavilion, or open bus shelter',
      saferChoice: 'Use a fully enclosed wired building or hard-top metal car',
    ),
    _OutdoorComparison(
      avoid: 'Holding umbrellas, fishing rods, or sports bats',
      saferChoice: 'Set metal gear down and step away from bleachers and fences',
    ),
    _OutdoorComparison(
      avoid: 'Huddling tightly together with friends or family',
      saferChoice: 'Spread out at least 15 meters (50 ft) apart while moving to safety',
    ),
    _OutdoorComparison(
      avoid: 'Waiting outside until heavy rain begins falling',
      saferChoice: 'Leave immediately when thunder is heard; wait 30 min after it ends',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    final safeFg = isDark ? _safeGreenDark : _safeGreenLight;
    final safeBg = isDark ? _safeGreenBgDark : _safeGreenBgLight;
    final dangerFg = isDark ? _dangerRedDark : _dangerRedLight;
    final dangerBg = isDark ? _dangerRedBgDark : _dangerRedBgLight;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.air_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Outdoor Safety Guide',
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
          // Navy-to-Sky hero banner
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
                  'Caught Outdoors? Act Fast.',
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
                  'No place outdoors is truly safe during a thunderstorm. Always head toward an enclosed building or hard-top metal vehicle first.',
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
          const SizedBox(height: 16),

          // Urgent danger sign alert
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.cautionContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.caution.withValues(alpha: 0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: palette.caution, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Immediate Strike Warning Signs',
                        style: textTheme.titleSmall?.copyWith(
                          color: palette.caution,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'If your hair stands on end, your skin tingles, or you hear a buzzing sound from metal objects, lightning may strike seconds away. Drop into the low crouch immediately.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurface,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Section 1: What to Do Step by Step
          const AppSectionHeader(title: 'What to Do Step by Step'),
          const SizedBox(height: 8),
          ..._steps.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(item.icon, color: AppColors.skyPrimary, size: 22),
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
                                    '${item.step}. ${item.title}',
                                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                StatusBadge(
                                  label: item.tag,
                                  foregroundColor: colors.secondary,
                                  backgroundColor: colors.primaryContainer,
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              item.description,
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
          const SizedBox(height: 16),

          // Section 2: Unsafe Outdoor Spots
          const AppSectionHeader(title: 'Unsafe Outdoor Spots to Avoid'),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _unsafeSpots.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 112,
            ),
            itemBuilder: (context, index) {
              final spot = _unsafeSpots[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: dangerBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(spot.icon, color: dangerFg, size: 17),
                          ),
                          const Spacer(),
                          Icon(Icons.do_not_disturb_on_rounded, color: dangerFg, size: 16),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            spot.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            spot.reason,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 22),

          // Section 3: Safer Choices vs Actions to Avoid
          const AppSectionHeader(title: 'Safer Choices vs. Actions to Avoid'),
          const SizedBox(height: 8),
          ..._comparisons.map(
            (pair) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: dangerBg,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber_rounded, color: dangerFg, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Avoid: ${pair.avoid}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: dangerFg,
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: safeBg,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_circle_rounded, color: safeFg, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Safer: ${pair.saferChoice}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: safeFg,
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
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
            ),
          ),
          const SizedBox(height: 10),

          // 30-30 reminder card
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(Icons.timer_rounded, color: colors.secondary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Stay sheltered for at least 30 minutes after the last thunder rumble — lightning can strike even after rain stops.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}
