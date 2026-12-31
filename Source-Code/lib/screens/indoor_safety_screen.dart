import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/onboarding/onboarding_illustration.dart';

class _IndoorAdviceItem {
  const _IndoorAdviceItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.tag,
  });

  final IconData icon;
  final String title;
  final String description;
  final String tag;
}

class _StayAwayItem {
  const _StayAwayItem({
    required this.icon,
    required this.label,
    required this.reason,
  });

  final IconData icon;
  final String label;
  final String reason;
}

class _ChoiceComparison {
  const _ChoiceComparison({
    required this.avoid,
    required this.saferChoice,
  });

  final String avoid;
  final String saferChoice;
}

/// Comprehensive Indoor Thunderstorm Safety Guide explaining how to stay safe,
/// what to stay away from, safer choices, and actions to avoid.
class IndoorSafetyScreen extends StatelessWidget {
  const IndoorSafetyScreen({super.key});

  static const Color _safeGreenLight = Color(0xFF15803D);
  static const Color _safeGreenBgLight = Color(0xFFDCFCE7);
  static const Color _safeGreenDark = Color(0xFF4ADE80);
  static const Color _safeGreenBgDark = Color(0xFF143523);

  static const Color _dangerRedLight = Color(0xFFB91C1C);
  static const Color _dangerRedBgLight = Color(0xFFFEE2E2);
  static const Color _dangerRedDark = Color(0xFFF87171);
  static const Color _dangerRedBgDark = Color(0xFF3F1317);

  static const List<_IndoorAdviceItem> _duringStormAdvice = [
    _IndoorAdviceItem(
      icon: Icons.meeting_room_rounded,
      title: 'Choose an Interior Room',
      description:
          'Move to a room without outside walls or skylights, ideally on a lower floor. Close interior doors for extra protection.',
      tag: 'Best Spot',
    ),
    _IndoorAdviceItem(
      icon: Icons.window_rounded,
      title: 'Close & Latch Windows and Doors',
      description:
          'Shut all windows, blinds, and balcony doors tightly before strong gusts arrive to block wind-driven rain and flying debris.',
      tag: 'Wind & Glass',
    ),
    _IndoorAdviceItem(
      icon: Icons.power_off_rounded,
      title: 'Unplug Non-Essential Appliances Early',
      description:
          'Before thunder gets close, unplug TVs, computers, and Wi-Fi routers. Once lightning is overhead, leave plugs alone.',
      tag: 'Surge Safety',
    ),
    _IndoorAdviceItem(
      icon: Icons.pets_rounded,
      title: 'Bring Family & Pets Inside',
      description:
          'Account for everyone quickly and bring pets indoors away from glass doors, patios, and metal crates.',
      tag: 'Household',
    ),
    _IndoorAdviceItem(
      icon: Icons.flashlight_on_rounded,
      title: 'Keep Battery Lights Ready',
      description:
          'Keep an LED flashlight, spare batteries, and a charged power bank nearby in case of sudden power cuts.',
      tag: 'Blackout',
    ),
  ];

  static const List<_StayAwayItem> _stayAwayItems = [
    _StayAwayItem(
      icon: Icons.water_drop_rounded,
      label: 'Showers & Faucets',
      reason: 'Pipes can carry current',
    ),
    _StayAwayItem(
      icon: Icons.window_rounded,
      label: 'Windows & Glass',
      reason: 'Risk of shattering debris',
    ),
    _StayAwayItem(
      icon: Icons.electrical_services_rounded,
      label: 'Wall Chargers',
      reason: 'Surge shock hazard',
    ),
    _StayAwayItem(
      icon: Icons.phone_rounded,
      label: 'Corded Phones',
      reason: 'Wired line conduction',
    ),
    _StayAwayItem(
      icon: Icons.foundation_rounded,
      label: 'Concrete Walls',
      reason: 'Metal rebar conducts',
    ),
    _StayAwayItem(
      icon: Icons.balcony_rounded,
      label: 'Open Porches',
      reason: 'Partially exposed area',
    ),
  ];

  static const List<_ChoiceComparison> _comparisons = [
    _ChoiceComparison(
      avoid: 'Taking a shower, bath, or washing dishes',
      saferChoice: 'Wait 30 minutes after the last thunder before using running water',
    ),
    _ChoiceComparison(
      avoid: 'Using a phone or laptop plugged into the wall',
      saferChoice: 'Unplug first and run devices safely on battery or a power bank',
    ),
    _ChoiceComparison(
      avoid: 'Lighting open-flame candles during a blackout',
      saferChoice: 'Use LED flashlights, headlamps, or lanterns instead',
    ),
    _ChoiceComparison(
      avoid: 'Standing near windows or porches to watch lightning',
      saferChoice: 'Stay comfortably in an interior room away from glass',
    ),
    _ChoiceComparison(
      avoid: 'Lying flat on a concrete basement or garage floor',
      saferChoice: 'Sit on a wooden chair, sofa, or dry insulated mat',
    ),
    _ChoiceComparison(
      avoid: 'Calling on a corded landline telephone',
      saferChoice: 'Use a cordless mobile phone powered only by its battery',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final safeFg = isDark ? _safeGreenDark : _safeGreenLight;
    final safeBg = isDark ? _safeGreenBgDark : _safeGreenBgLight;
    final dangerFg = isDark ? _dangerRedDark : _dangerRedLight;
    final dangerBg = isDark ? _dangerRedBgDark : _dangerRedBgLight;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.home_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Indoor Safety Guide',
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
          // Navy-to-Sky hero card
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
                  type: OnboardingIllustrationType.safety,
                  size: 164,
                ),
                const SizedBox(height: 16),
                const Text(
                  'How to Stay Safe Indoors',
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
                  'A fully enclosed building with wiring and plumbing is one of the safest places during a thunderstorm — as long as you avoid indoor electrical and water paths.',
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

          // Section 1: During a Thunderstorm
          const AppSectionHeader(title: 'During a Thunderstorm'),
          const SizedBox(height: 8),
          ..._duringStormAdvice.map(
            (item) => Padding(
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
                                    item.title,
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

          // Section 2: What to Stay Away From
          const AppSectionHeader(title: 'Stay Away From These Inside'),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _stayAwayItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 112,
            ),
            itemBuilder: (context, index) {
              final hazard = _stayAwayItems[index];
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
                            child: Icon(hazard.icon, color: dangerFg, size: 17),
                          ),
                          const Spacer(),
                          Icon(Icons.do_not_disturb_on_rounded, color: dangerFg, size: 16),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hazard.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            hazard.reason,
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

          // All-clear reminder pill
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
                      'When is it safe to step outside? Wait at least 30 minutes after the last thunder before opening doors or heading back out.',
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
