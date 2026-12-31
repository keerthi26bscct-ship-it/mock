import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/status_badge.dart';

class _AfterStormHazard {
  const _AfterStormHazard({
    required this.icon,
    required this.title,
    required this.badge,
    required this.summary,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String badge;
  final String summary;
  final String action;
}

class _RecoveryStep {
  const _RecoveryStep({
    required this.step,
    required this.title,
    required this.detail,
  });

  final String step;
  final String title;
  final String detail;
}

class _PostStormComparison {
  const _PostStormComparison({
    required this.avoid,
    required this.saferChoice,
  });

  final String avoid;
  final String saferChoice;
}

/// Dedicated After-Storm Safety page covering precautions once a thunderstorm passes,
/// including fallen power lines, damaged electrical equipment, flooded areas, and unstable trees.
class AfterStormScreen extends StatelessWidget {
  const AfterStormScreen({super.key});

  static const Color _safeGreenLight = Color(0xFF15803D);
  static const Color _safeGreenBgLight = Color(0xFFDCFCE7);
  static const Color _safeGreenDark = Color(0xFF4ADE80);
  static const Color _safeGreenBgDark = Color(0xFF143523);

  static const Color _dangerRedLight = Color(0xFFB91C1C);
  static const Color _dangerRedBgLight = Color(0xFFFEE2E2);
  static const Color _dangerRedDark = Color(0xFFF87171);
  static const Color _dangerRedBgDark = Color(0xFF3F1317);

  static const List<_AfterStormHazard> _hazards = [
    _AfterStormHazard(
      icon: Icons.electric_bolt_rounded,
      title: 'Fallen Power Lines',
      badge: 'Lethal Risk',
      summary:
          'Downed cables can still carry deadly electricity even when they make no sound or sparks. Wet ground nearby can also be energized.',
      action: 'Stay at least 10 meters (35 ft) away and report immediately to utility or emergency services.',
    ),
    _AfterStormHazard(
      icon: Icons.electrical_services_rounded,
      title: 'Damaged Electrical Equipment',
      badge: 'Shock Risk',
      summary:
          'Water-soaked switches, outlets, appliances, and breaker boxes can trigger electric shocks or electrical fires when switched back on.',
      action: 'Do not touch wet appliances or panels — wait for a qualified electrician to inspect them first.',
    ),
    _AfterStormHazard(
      icon: Icons.flood_rounded,
      title: 'Flooded Areas',
      badge: 'Hidden Danger',
      summary:
          'Standing floodwater hides deep holes, sharp debris, open drains, sewage, and possibly energized fallen cables.',
      action: 'Turn around and take a dry route. Never walk, play, or drive through flooded streets.',
    ),
    _AfterStormHazard(
      icon: Icons.park_rounded,
      title: 'Unstable Trees & Debris',
      badge: 'Fall Hazard',
      summary:
          'Wind-weakened branches, leaning trees, loose roof sheets, and broken glass can still fall unexpectedly after the rain stops.',
      action: 'Avoid standing under damaged trees or broken eaves and keep children and pets clear.',
    ),
  ];

  static const List<_RecoveryStep> _steps = [
    _RecoveryStep(
      step: '1',
      title: 'Wait for the 30-Minute All-Clear',
      detail: 'Stay indoors until 30 full minutes pass after the final rumble of thunder.',
    ),
    _RecoveryStep(
      step: '2',
      title: 'Check Family & Injuries First',
      detail: 'Make sure everyone is safe and use basic first aid or call emergency services if needed.',
    ),
    _RecoveryStep(
      step: '3',
      title: 'Inspect Slowly From a Safe Distance',
      detail: 'Look around with shoes on and an LED flashlight; do not enter damaged structures.',
    ),
    _RecoveryStep(
      step: '4',
      title: 'Report Downed Lines & Blocked Roads',
      detail: 'Warn neighbors and contact local utility or municipal emergency helplines right away.',
    ),
    _RecoveryStep(
      step: '5',
      title: 'Document Damage & Restock Your Kit',
      detail: 'Take clear photos before cleanup and replace used water, batteries, or first-aid items.',
    ),
  ];

  static const List<_PostStormComparison> _comparisons = [
    _PostStormComparison(
      avoid: 'Stepping near a fallen cable or driving over it',
      saferChoice: 'Keep 10 m (35 ft) away and call your local power authority',
    ),
    _PostStormComparison(
      avoid: 'Switching on wet appliances or wall sockets',
      saferChoice: 'Keep breakers off until dry and checked by an electrician',
    ),
    _PostStormComparison(
      avoid: 'Walking barefoot or driving across flooded lanes',
      saferChoice: 'Wear sturdy shoes on dry ground and choose an alternate path',
    ),
    _PostStormComparison(
      avoid: 'Running generators inside homes, garages, or balconies',
      saferChoice: 'Place generators outdoors far from windows and doors',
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
            Icon(Icons.cloud_done_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'After-Storm Safety',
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
          // Navy-to-sky hero banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyDeep, Color(0xFF0E4F88), AppColors.skyPrimary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.cloud_done_rounded, color: AppColors.white, size: 26),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'After the Storm Passes',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Many injuries happen after the rain stops. Wait 30 minutes past the last thunder, then watch carefully for the four major hazards below.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Section 1: Four Major Post-Storm Hazards
          const AppSectionHeader(title: 'Major Hazards to Avoid'),
          const SizedBox(height: 8),
          ..._hazards.map(
            (hazard) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: dangerBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(hazard.icon, color: dangerFg, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              hazard.title,
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          StatusBadge(
                            label: hazard.badge,
                            foregroundColor: dangerFg,
                            backgroundColor: dangerBg,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        hazard.summary,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.42,
                        ),
                      ),
                      const SizedBox(height: 10),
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
                            Icon(Icons.check_circle_rounded, color: safeFg, size: 17),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                hazard.action,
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
          const SizedBox(height: 12),

          // Section 2: Safe Recovery Steps
          const AppSectionHeader(title: 'Safe Recovery Steps'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: List.generate(_steps.length, (index) {
                  final item = _steps[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: index == _steps.length - 1 ? 0 : 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.skyPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            item.step,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.detail,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Section 3: Safer Choices vs Actions to Avoid
          const AppSectionHeader(title: 'Safer Choices vs. Actions to Avoid'),
          const SizedBox(height: 8),
          ..._comparisons.map(
            (pair) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: dangerBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber_rounded, color: dangerFg, size: 17),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Avoid: ${pair.avoid}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: dangerFg,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: safeBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_circle_rounded, color: safeFg, size: 17),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Safer: ${pair.saferChoice}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: safeFg,
                                  fontWeight: FontWeight.w700,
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
          ],
        ),
      ),
    );
  }
}
