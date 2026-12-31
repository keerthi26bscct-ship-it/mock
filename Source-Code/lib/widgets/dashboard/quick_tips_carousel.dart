import 'package:material_ui/material_ui.dart';

import '../../core/constants/storm_safety_data.dart';
import '../../models/safety_guide.dart';
import '../../theme/app_colors.dart';

enum StormTipCategory {
  all('All'),
  before('Before Storm'),
  during('During Storm'),
  after('After Storm');

  const StormTipCategory(this.label);

  final String label;
}

class _QuickTipItem {
  const _QuickTipItem({
    required this.icon,
    required this.title,
    required this.caption,
    required this.category,
    required this.guideId,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String caption;
  final StormTipCategory category;
  final String guideId;
  final Color accent;
}

/// Interactive Quick Safety Tips section with category pills for
/// Before Storm, During Storm, and After Storm displayed in rounded cards.
class QuickTipsCarousel extends StatefulWidget {
  const QuickTipsCarousel({
    super.key,
    required this.onOpenGuide,
  });

  final ValueChanged<SafetyGuide> onOpenGuide;

  @override
  State<QuickTipsCarousel> createState() => _QuickTipsCarouselState();
}

class _QuickTipsCarouselState extends State<QuickTipsCarousel> {
  StormTipCategory _selectedCategory = StormTipCategory.all;

  static const List<_QuickTipItem> _tips = [
    // Before Storm
    _QuickTipItem(
      icon: Icons.battery_charging_full_rounded,
      title: 'Charge Devices',
      caption: 'Top up phones and power banks early in case of outages.',
      category: StormTipCategory.before,
      guideId: 'power-outage',
      accent: AppColors.skyPrimary,
    ),
    _QuickTipItem(
      icon: Icons.power_off_rounded,
      title: 'Unplug Electronics',
      caption: 'Disconnect TVs, routers, and PCs before lightning arrives.',
      category: StormTipCategory.before,
      guideId: 'indoors-core',
      accent: AppColors.navyPrimary,
    ),
    _QuickTipItem(
      icon: Icons.window_rounded,
      title: 'Secure Loose Items',
      caption: 'Close windows and bring in light patio items from wind gusts.',
      category: StormTipCategory.before,
      guideId: 'indoors-core',
      accent: Color(0xFF0284C7),
    ),
    // During Storm
    _QuickTipItem(
      icon: Icons.home_rounded,
      title: 'Move Indoors',
      caption: 'Enter a sturdy enclosed building as soon as you hear thunder.',
      category: StormTipCategory.during,
      guideId: 'indoors-core',
      accent: AppColors.skyPrimary,
    ),
    _QuickTipItem(
      icon: Icons.water_drop_outlined,
      title: 'Avoid Plumbing',
      caption: 'Skip showers, dishwashing, and faucets until the storm passes.',
      category: StormTipCategory.during,
      guideId: 'indoors-core',
      accent: AppColors.navyPrimary,
    ),
    _QuickTipItem(
      icon: Icons.directions_car_rounded,
      title: 'Vehicle Shelter',
      caption: 'Stay inside a hard-top metal car with all windows rolled up.',
      category: StormTipCategory.during,
      guideId: 'vehicle-safety',
      accent: Color(0xFF0284C7),
    ),
    _QuickTipItem(
      icon: Icons.timer_rounded,
      title: '30-30 Rule',
      caption: 'Wait 30 full minutes after the last thunder before going out.',
      category: StormTipCategory.during,
      guideId: 'outdoors-caught',
      accent: AppColors.skyPrimary,
    ),
    // After Storm
    _QuickTipItem(
      icon: Icons.electric_bolt_rounded,
      title: 'Watch Downed Lines',
      caption: 'Stay at least 10 m away from fallen wires — assume they are live.',
      category: StormTipCategory.after,
      guideId: 'power-outage',
      accent: Color(0xFFDC2626),
    ),
    _QuickTipItem(
      icon: Icons.flood_rounded,
      title: 'Avoid Floodwater',
      caption: 'Do not walk or drive through puddles hiding debris or deep holes.',
      category: StormTipCategory.after,
      guideId: 'vehicle-safety',
      accent: Color(0xFFD97706),
    ),
    _QuickTipItem(
      icon: Icons.medical_services_rounded,
      title: 'Check & Restock',
      caption: 'Check family safely, document damage, and restock your storm kit.',
      category: StormTipCategory.after,
      guideId: 'first-aid',
      accent: Color(0xFF15803D),
    ),
  ];

  SafetyGuide _guideFor(String id) {
    return StormSafetyData.guides.firstWhere(
      (guide) => guide.id == id,
      orElse: () => StormSafetyData.guides.first,
    );
  }

  String _shortBadge(StormTipCategory category) => switch (category) {
        StormTipCategory.before => 'Before',
        StormTipCategory.during => 'During',
        StormTipCategory.after => 'After',
        StormTipCategory.all => 'Tip',
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final visibleTips = _selectedCategory == StormTipCategory.all
        ? _tips
        : _tips.where((tip) => tip.category == _selectedCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category filter pill row: All | Before Storm | During Storm | After Storm
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: StormTipCategory.values.map((category) {
              final isSelected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(category.label),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategory = category),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        // Horizontal attractive rounded tip cards
        SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: visibleTips.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final tip = visibleTips[index];
              return SizedBox(
                width: 208,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => widget.onOpenGuide(_guideFor(tip.guideId)),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: tip.accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(tip.icon, color: tip.accent, size: 19),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _shortBadge(tip.category),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: colors.onSurfaceVariant,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            tip.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 5),
                          Expanded(
                            child: Text(
                              tip.caption,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.38,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
