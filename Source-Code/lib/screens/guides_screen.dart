import 'package:material_ui/material_ui.dart';

import '../core/constants/storm_safety_data.dart';
import '../core/enums/storm_enums.dart';
import '../routes/app_routes.dart';
import '../widgets/common/empty_state_view.dart';
import '../widgets/safety/guide_card.dart';

class GuidesScreen extends StatefulWidget {
  const GuidesScreen({super.key});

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Guides', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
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
      ),
    );
  }
}
