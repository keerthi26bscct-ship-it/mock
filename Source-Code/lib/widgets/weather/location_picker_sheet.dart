import 'package:material_ui/material_ui.dart';

import '../../models/weather_location.dart';
import '../../providers/storm_scope.dart';
import '../../theme/app_colors.dart';

/// Shows an explicit in-app explanation before requesting Android location permission.
Future<bool> showLocationPermissionDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(dialogContext).colorScheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.location_on_rounded,
          color: AppColors.skyPrimary,
          size: 28,
        ),
      ),
      title: const Text('Use Your Location?'),
      content: const Text(
        'StormSafe uses your approximate device location only to fetch local weather conditions from Open-Meteo and check official thunderstorm alerts where available. You can also choose a city manually.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Choose Manually'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Allow Location'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Opens the reusable manual city search & device location picker modal sheet.
Future<void> showLocationPickerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _LocationPickerSheet(),
  );
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet();

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _requestCurrentLocation() async {
    final weather = StormScope.of(context).weather;
    final allowed = await showLocationPermissionDialog(context);
    if (!allowed || !mounted) return;

    final success = await weather.useCurrentLocation();
    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickCity(WeatherLocation city) async {
    final weather = StormScope.of(context).weather;
    weather.clearSearchResults();
    Navigator.of(context).pop();
    await weather.selectLocation(city, fetchNow: true);
  }

  @override
  Widget build(BuildContext context) {
    final weather = StormScope.of(context).weather;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        builder: (context, scrollController) {
          return ListenableBuilder(
            listenable: weather,
            builder: (context, _) {
              final results = weather.searchResults;
              return Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.outlineVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Choose Weather Location',
                            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: weather.isLocating ? null : _requestCurrentLocation,
                            icon: weather.isLocating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : const Icon(Icons.my_location_rounded),
                            label: Text(
                              weather.isLocating
                                  ? 'Getting Location...'
                                  : 'Use Current Location',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (query) => weather.searchCities(query),
                          decoration: InputDecoration(
                            hintText: 'Search city name (e.g., Bengaluru, Miami)...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: IconButton(
                              tooltip: 'Search',
                              onPressed: () => weather.searchCities(_searchController.text),
                              icon: weather.isSearching
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2.2),
                                    )
                                  : const Icon(Icons.arrow_forward_rounded),
                            ),
                          ),
                        ),
                        if (weather.locationError != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: colors.errorContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              weather.locationError!,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onErrorContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      children: [
                        if (results.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                            child: Text(
                              'Search Results',
                              style: textTheme.labelLarge?.copyWith(color: colors.primary),
                            ),
                          ),
                          ...results.map(
                            (city) => Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.skyPrimary,
                                ),
                                title: Text(
                                  city.name,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(city.subtitleLabel),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () => _pickCity(city),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                          child: Text(
                            'Quick Cities',
                            style: textTheme.labelLarge?.copyWith(color: colors.primary),
                          ),
                        ),
                        ...WeatherLocation.presetCities.map(
                          (city) {
                            final isSelected = weather.selectedLocation?.name == city.name &&
                                weather.selectedLocation?.country == city.country;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Icon(
                                  isSelected
                                      ? Icons.check_circle_rounded
                                      : Icons.location_city_rounded,
                                  color: isSelected
                                      ? AppColors.skyPrimary
                                      : colors.onSurfaceVariant,
                                ),
                                title: Text(
                                  city.name,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(city.subtitleLabel),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () => _pickCity(city),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
