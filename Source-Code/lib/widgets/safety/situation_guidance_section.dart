import 'package:material_ui/material_ui.dart';

import '../../core/constants/storm_safety_data.dart';
import '../../models/safety_guide.dart';
import '../../theme/app_colors.dart';
import '../common/status_badge.dart';

class _SituationOption {
  const _SituationOption({
    required this.guideId,
    required this.label,
    required this.icon,
  });

  final String guideId;
  final String label;
  final IconData icon;
}

/// Interactive situation-wise safety guidance section covering five real-world
/// scenarios: Indoors, Outdoors, In a Vehicle, At School, and Near Water.
class SituationGuidanceSection extends StatefulWidget {
  const SituationGuidanceSection({
    super.key,
    required this.onOpenGuide,
  });

  final ValueChanged<SafetyGuide> onOpenGuide;

  @override
  State<SituationGuidanceSection> createState() => _SituationGuidanceSectionState();
}

class _SituationGuidanceSectionState extends State<SituationGuidanceSection> {
  static const List<_SituationOption> _situations = [
    _SituationOption(
      guideId: 'indoors-core',
      label: 'Indoors',
      icon: Icons.home_rounded,
    ),
    _SituationOption(
      guideId: 'outdoors-caught',
      label: 'Outdoors',
      icon: Icons.air_rounded,
    ),
    _SituationOption(
      guideId: 'vehicle-safety',
      label: 'Vehicle',
      icon: Icons.directions_car_rounded,
    ),
    _SituationOption(
      guideId: 'school-safety',
      label: 'At School',
      icon: Icons.school_rounded,
    ),
    _SituationOption(
      guideId: 'water-safety',
      label: 'Near Water',
      icon: Icons.water_rounded,
    ),
  ];

  int _selectedIndex = 0;

  SafetyGuide _guideFor(String id) {
    return StormSafetyData.guides.firstWhere(
      (guide) => guide.id == id,
      orElse: () => StormSafetyData.guides.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;
    final selected = _situations[_selectedIndex];
    final guide = _guideFor(selected.guideId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Situation selector pill cards
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _situations.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final option = _situations[index];
              final isSelected = index == _selectedIndex;

              return Material(
                color: isSelected ? AppColors.navyPrimary : colors.surface,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _selectedIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 88,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.skyBright
                            : colors.outlineVariant,
                        width: isSelected ? 1.8 : 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.skyBright.withValues(alpha: 0.22)
                                : colors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            option.icon,
                            size: 20,
                            color: isSelected
                                ? AppColors.skySoft
                                : AppColors.skyPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          option.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: textTheme.labelSmall?.copyWith(
                            color: isSelected ? AppColors.white : colors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Selected situation concise Do's & Don'ts preview card
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: Card(
            key: ValueKey(guide.id),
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
                        child: Icon(selected.icon, color: AppColors.skyPrimary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              guide.title,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              guide.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      StatusBadge(
                        label: guide.priorityLabel,
                        foregroundColor: colors.secondary,
                        backgroundColor: colors.primaryContainer,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _PreviewBulletGroup(
                    heading: 'Do Right Away',
                    icon: Icons.check_circle_rounded,
                    color: palette.safe,
                    items: guide.doList.take(2).toList(),
                  ),
                  const SizedBox(height: 12),
                  _PreviewBulletGroup(
                    heading: 'Avoid',
                    icon: Icons.cancel_rounded,
                    color: palette.critical,
                    items: guide.dontList.take(2).toList(),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () => widget.onOpenGuide(guide),
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: Text('Read full ${selected.label.toLowerCase()} guide'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PreviewBulletGroup extends StatelessWidget {
  const _PreviewBulletGroup({
    required this.heading,
    required this.icon,
    required this.color,
    required this.items,
  });

  final String heading;
  final IconData icon;
  final Color color;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              heading,
              style: textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      height: 1.38,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
