import 'package:material_ui/material_ui.dart';

import '../core/enums/storm_enums.dart';
import '../models/lightning_reading.dart';
import '../models/official_weather_alert.dart';
import '../providers/storm_scope.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/empty_state_view.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/weather/location_picker_sheet.dart';

enum WeatherAlertCategory {
  all('All'),
  normal('Normal'),
  watch('Watch'),
  warning('Warning');

  const WeatherAlertCategory(this.label);

  final String label;
}

class _AlertGuideDefinition {
  const _AlertGuideDefinition({
    required this.category,
    required this.title,
    required this.icon,
    required this.meaning,
    required this.instruction,
  });

  final WeatherAlertCategory category;
  final String title;
  final IconData icon;
  final String meaning;
  final String instruction;
}

/// Weather Alerts screen displaying:
/// - Real official alerts from NWS (api.weather.gov) where available,
/// - Timestamped alerts from user-logged Flash-to-Bang readings, and
/// - Official Normal, Watch, and Warning reference definitions.
/// Never generates fake live weather alerts.
class WeatherAlertsScreen extends StatefulWidget {
  const WeatherAlertsScreen({super.key});

  @override
  State<WeatherAlertsScreen> createState() => _WeatherAlertsScreenState();
}

class _WeatherAlertsScreenState extends State<WeatherAlertsScreen> {
  WeatherAlertCategory _selectedCategory = WeatherAlertCategory.all;

  static const List<_AlertGuideDefinition> _definitions = [
    _AlertGuideDefinition(
      category: WeatherAlertCategory.normal,
      title: 'Normal Conditions',
      icon: Icons.cloud_done_rounded,
      meaning:
          'No active thunderstorm warning has been issued for your area. Sky conditions are calm or distant clouds are not threatening.',
      instruction:
          'Continue regular activities, keep your phone charged, and glance at official meteorological forecasts before outdoor trips.',
    ),
    _AlertGuideDefinition(
      category: WeatherAlertCategory.watch,
      title: 'Thunderstorm Watch',
      icon: Icons.visibility_rounded,
      meaning:
          'Atmospheric conditions are favorable for thunderstorms to develop. Storms may form later — be prepared to act quickly.',
      instruction:
          'Review your Pre-Storm checklist, keep sturdy shelter nearby, secure loose outdoor items, and watch for darkening skies or sudden gusts.',
    ),
    _AlertGuideDefinition(
      category: WeatherAlertCategory.warning,
      title: 'Thunderstorm Warning',
      icon: Icons.warning_rounded,
      meaning:
          'A thunderstorm or lightning strike is occurring nearby or approaching rapidly. Immediate protective action is required.',
      instruction:
          'Move indoors immediately, avoid windows, running water, and corded devices, stay off flooded roads, and wait 30 minutes after the last thunder.',
    ),
  ];

  WeatherAlertCategory _categoryForReading(LightningReading reading) =>
      switch (reading.riskLevel) {
        StormRiskLevel.safe => WeatherAlertCategory.normal,
        StormRiskLevel.caution => WeatherAlertCategory.watch,
        StormRiskLevel.danger || StormRiskLevel.critical => WeatherAlertCategory.warning,
      };

  WeatherAlertCategory _categoryForOfficial(OfficialWeatherAlert alert) =>
      switch (alert.tier) {
        OfficialAlertTier.normal => WeatherAlertCategory.normal,
        OfficialAlertTier.watch => WeatherAlertCategory.watch,
        OfficialAlertTier.warning => WeatherAlertCategory.warning,
      };

  Color _foregroundFor(WeatherAlertCategory category, StormRiskPalette palette) =>
      switch (category) {
        WeatherAlertCategory.normal => palette.safe,
        WeatherAlertCategory.watch => palette.caution,
        WeatherAlertCategory.warning => palette.critical,
        WeatherAlertCategory.all => palette.safe,
      };

  Color _backgroundFor(WeatherAlertCategory category, StormRiskPalette palette) =>
      switch (category) {
        WeatherAlertCategory.normal => palette.safeContainer,
        WeatherAlertCategory.watch => palette.cautionContainer,
        WeatherAlertCategory.warning => palette.criticalContainer,
        WeatherAlertCategory.all => palette.safeContainer,
      };

  IconData _iconFor(WeatherAlertCategory category) => switch (category) {
        WeatherAlertCategory.normal => Icons.cloud_done_rounded,
        WeatherAlertCategory.watch => Icons.visibility_rounded,
        WeatherAlertCategory.warning => Icons.warning_rounded,
        WeatherAlertCategory.all => Icons.notifications_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final scope = StormScope.of(context);
    final storm = scope.storm;
    final weather = scope.weather;
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.notifications_active_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Weather Alerts',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Choose location',
            onPressed: () => showLocationPickerSheet(context),
            icon: const Icon(Icons.location_on_outlined),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([storm, weather]),
        builder: (context, _) {
          final filteredOfficial = weather.officialAlerts.where((alert) {
            if (_selectedCategory == WeatherAlertCategory.all) return true;
            return _categoryForOfficial(alert) == _selectedCategory;
          }).toList();

          final filteredReadings = storm.readings.where((reading) {
            if (_selectedCategory == WeatherAlertCategory.all) return true;
            return _categoryForReading(reading) == _selectedCategory;
          }).toList();

          final filteredGuides = _definitions.where((def) {
            if (_selectedCategory == WeatherAlertCategory.all) return true;
            return def.category == _selectedCategory;
          }).toList();

          final bannerTitle = !weather.hasLocation
              ? 'Select a Location for Official Alerts'
              : weather.alertsCoverageAvailable
                  ? 'Official NWS Alert Feed Active'
                  : 'Official Feed Unavailable for Location';

          final bannerBody = !weather.hasLocation
              ? 'Pick a city manually or grant location permission to fetch real weather and official alerts where available. StormSafe never generates fake live alerts.'
              : weather.alertsCoverageAvailable
                  ? 'Showing real active advisories for ${weather.selectedLocation!.displayLabel} from api.weather.gov.'
                  : weather.alertsStatusNote ??
                      'Official NWS alerts are available for US locations when online. Check your local meteorological authority outside the US.';

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Transparent live/offline status banner
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.navyDeep, Color(0xFF0E4F88)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            weather.alertsCoverageAvailable
                                ? Icons.verified_user_rounded
                                : Icons.cloud_off_rounded,
                            color: AppColors.skySoft,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bannerTitle,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                bannerBody,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.84),
                                  fontSize: 12.5,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () => showLocationPickerSheet(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.navyDeep,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          ),
                          icon: const Icon(Icons.location_on_rounded, size: 17),
                          label: Text(
                            weather.hasLocation ? 'Change Location' : 'Choose Location',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        if (weather.hasLocation)
                          OutlinedButton.icon(
                            onPressed: weather.isLoadingWeather
                                ? null
                                : () => weather.refreshWeatherAndAlerts(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 17),
                            label: const Text('Refresh', style: TextStyle(fontSize: 13)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Category filter pills: All | Normal | Watch | Warning
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: WeatherAlertCategory.values.map((category) {
                    final selected = _selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category.label),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedCategory = category),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),

              // Section 1: Official API Weather Alerts (where available)
              AppSectionHeader(
                title: 'Official Alerts (${filteredOfficial.length})',
              ),
              const SizedBox(height: 8),
              if (filteredOfficial.isEmpty)
                Card(
                  child: EmptyStateView(
                    icon: Icons.verified_outlined,
                    title: weather.alertsCoverageAvailable
                        ? 'No active official alerts'
                        : 'No official alerts loaded',
                    subtitle: weather.alertsCoverageAvailable
                        ? 'There are currently no active NWS alerts matching this filter for ${weather.selectedLocation!.displayLabel}.'
                        : 'StormSafe never fabricates live warnings. Select a supported location when online to check official alerts.',
                  ),
                )
              else
                ...filteredOfficial.map((alert) {
                  final cat = _categoryForOfficial(alert);
                  final fg = _foregroundFor(cat, palette);
                  final bg = _backgroundFor(cat, palette);
                  final issued = alert.effective != null
                      ? AppFormatters.formatClockTime(alert.effective!.toLocal())
                      : null;
                  final expires = alert.expires != null
                      ? AppFormatters.formatClockTime(alert.expires!.toLocal())
                      : null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(_iconFor(cat), color: fg, size: 20),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        alert.event,
                                        style: textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        alert.areaDesc,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: cat.label,
                                  foregroundColor: fg,
                                  backgroundColor: bg,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              alert.instruction,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurface,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              [
                                if (issued != null) 'Issued $issued',
                                if (expires != null) 'Until $expires',
                                alert.source,
                              ].join(' • '),
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 22),

              // Section 2: User-logged timestamped local alerts
              AppSectionHeader(
                title: 'Your Logged Storm Alerts (${filteredReadings.length})',
              ),
              const SizedBox(height: 8),
              if (filteredReadings.isEmpty)
                Card(
                  child: EmptyStateView(
                    icon: Icons.notifications_none_rounded,
                    title: 'No alerts in this category',
                    subtitle: _selectedCategory == WeatherAlertCategory.all
                        ? 'Log a lightning reading in the Tracker to record a timestamped local alert.'
                        : 'No user-logged readings currently fall under ${_selectedCategory.label}.',
                  ),
                )
              else
                ...filteredReadings.map((reading) {
                  final cat = _categoryForReading(reading);
                  final fg = _foregroundFor(cat, palette);
                  final bg = _backgroundFor(cat, palette);
                  final distanceText =
                      AppFormatters.formatDistance(reading.distanceKm, storm.distanceUnit);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(_iconFor(cat), color: fg, size: 20),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Local Reading • $distanceText',
                                        style: textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        '${AppFormatters.formatClockTime(reading.recordedAt)} '
                                        '(${AppFormatters.formatRelativeTime(reading.recordedAt)}) • '
                                        'User logged',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: cat.label,
                                  foregroundColor: fg,
                                  backgroundColor: bg,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Delay: ${AppFormatters.formatSeconds(reading.delaySeconds)}. '
                              '${reading.riskLevel.guidance}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurface,
                                height: 1.4,
                              ),
                            ),
                            if (reading.note != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Note: ${reading.note!}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 22),

              // Section 3: Reference Guide for Normal / Watch / Warning
              const AppSectionHeader(title: 'Alert Level Reference Guide'),
              const SizedBox(height: 8),
              ...filteredGuides.map((guide) {
                final fg = _foregroundFor(guide.category, palette);
                final bg = _backgroundFor(guide.category, palette);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: fg, width: 5)),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(guide.icon, color: fg, size: 20),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  guide.title,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              StatusBadge(
                                label: guide.category.label,
                                foregroundColor: fg,
                                backgroundColor: bg,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            guide.meaning,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: bg.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.shield_rounded, color: fg, size: 17),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Safety action: ${guide.instruction}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurface,
                                      fontWeight: FontWeight.w600,
                                      height: 1.38,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Reference only • Not a live weather alert',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              ],
            ),
          );
        },
      ),
    );
  }
}
