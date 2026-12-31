import 'package:material_ui/material_ui.dart';

import '../core/constants/storm_safety_data.dart';
import '../core/enums/storm_enums.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/empty_state_view.dart';
import '../widgets/safety/guide_card.dart';
import '../widgets/safety/situation_guidance_section.dart';

class GuidesScreen extends StatefulWidget {
  const GuidesScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  final TextEditingController _searchController = TextEditingController();
  SafetyCategory _selectedCategory = SafetyCategory.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = StormSafetyData.guides.where((guide) {
      final matchesCategory =
          _selectedCategory == SafetyCategory.all || guide.category == _selectedCategory;
      if (!matchesCategory) return false;
      if (normalizedQuery.isEmpty) return true;
      return guide.title.toLowerCase().contains(normalizedQuery) ||
          guide.subtitle.toLowerCase().contains(normalizedQuery) ||
          guide.summary.toLowerCase().contains(normalizedQuery) ||
          guide.doList.any((item) => item.toLowerCase().contains(normalizedQuery)) ||
          guide.dontList.any((item) => item.toLowerCase().contains(normalizedQuery));
    }).toList();

    final content = ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => AppRoutes.openAwareness(context),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.navyDeep, Color(0xFF0E4F88)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.skyBright.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.thunderstorm_rounded, color: AppColors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Storm Awareness Basics',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Why lightning happens, risks & safety rules',
                          style: TextStyle(
                            color: AppColors.skySoft,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded, color: AppColors.white, size: 20),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.fact_check_rounded, color: AppColors.skyPrimary),
            ),
            title: const Text(
              'Do’s & Don’ts Guide',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: const Text('Safe actions vs. dangerous hazards at a glance'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => AppRoutes.openDosAndDonts(context),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.commute_rounded, color: AppColors.skyPrimary),
            ),
            title: const Text(
              'Travel Safety Guide',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: const Text('Car, bus, bicycle & walking storm precautions'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => AppRoutes.openTravelSafety(context),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.notifications_active_rounded, color: AppColors.skyPrimary),
            ),
            title: const Text(
              'Weather Alerts & Levels',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: const Text('Normal, Watch & Warning meanings (no fake live feed)'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => AppRoutes.openWeatherAlerts(context),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.cloud_done_rounded, color: AppColors.skyPrimary),
            ),
            title: const Text(
              'After-Storm Safety Guide',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: const Text('Power lines, wet gear, floods & unstable trees'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => AppRoutes.openAfterStorm(context),
          ),
        ),
        const SizedBox(height: 18),
        const AppSectionHeader(title: 'Safety by Situation'),
        const SizedBox(height: 8),
        SituationGuidanceSection(
          onOpenGuide: (guide) => AppRoutes.openGuideDetail(context, guide),
        ),
        const SizedBox(height: 20),
        const AppSectionHeader(title: 'All Safety Guides'),
        const SizedBox(height: 8),
        TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search shelter, CPR, driving, myths...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: SafetyCategory.values.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category.label),
                    selected: _selectedCategory == category,
                    onSelected: (_) => setState(() => _selectedCategory = category),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            Card(
              child: EmptyStateView(
                icon: Icons.search_off,
                title: 'No matching guides',
                subtitle: 'Try clearing your search or choosing another category.',
                actionLabel: 'Reset filters',
                onAction: () {
                  _searchController.clear();
                  setState(() {
                    _query = '';
                    _selectedCategory = SafetyCategory.all;
                  });
                },
              ),
            )
          else
            ...filtered.map(
              (guide) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GuideCard(
                  guide: guide,
                  onTap: () => AppRoutes.openGuideDetail(context, guide),
                ),
              ),
            ),
        ],
      );

    if (widget.embedded) return content;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Guides', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: content,
    );
  }
}
