import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../providers/storm_scope.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/info_metric_tile.dart';
import '../widgets/dashboard/dashboard_contacts_strip.dart';
import '../widgets/dashboard/quick_tips_carousel.dart';
import '../widgets/dashboard/safety_alert_card.dart';
import '../widgets/dashboard/weather_status_card.dart';
import '../widgets/safety/quick_action_grid.dart';
import '../widgets/safety/situation_guidance_section.dart';
import '../widgets/storm/all_clear_countdown_card.dart';
import '../widgets/storm/reading_list_tile.dart';
import '../widgets/storm/stormsafe_logo.dart';
import '../widgets/weather/location_picker_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateToTab,
    required this.onOpenKit,
  });

  final ValueChanged<int> onNavigateToTab;
  final VoidCallback onOpenKit;

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final scope = StormScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const StormSafeLogo(size: 38, showGlow: false),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppConstants.appName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
                  ),
                  Text(
                    'Stay Alert. Stay Safe.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton.filledTonal(
              tooltip: 'Settings',
              style: IconButton.styleFrom(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.primary,
              ),
              onPressed: () => AppRoutes.openSettings(context),
              icon: const Icon(Icons.tune_rounded, size: 20),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          scope.storm,
          scope.preparedness,
          scope.contacts,
          scope.weather,
        ]),
        builder: (context, _) {
          final storm = scope.storm;
          final preparedness = scope.preparedness;
          final contacts = scope.contacts;
          final weather = scope.weather;
          final latest = storm.latestReading;

          final dashboardContacts = [
            ...contacts.personalContacts,
            ...contacts.presetHelplines,
          ];

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // 1. Welcome Message
              Padding(
                padding: const EdgeInsets.only(left: 2, bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_greetingText()}, Welcome!',
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Stay prepared — here is your thunderstorm safety dashboard.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Live Local Weather (Open-Meteo + Permission / Manual Picker)
              WeatherStatusCard(
                location: weather.selectedLocation,
                weather: weather.currentWeather,
                isLoading: weather.isLoadingWeather,
                errorMessage: weather.weatherError,
                isCached: weather.isCachedWeather,
                onChooseLocation: () => showLocationPickerSheet(context),
                onRefresh: () => weather.refreshWeatherAndAlerts(),
                onTrackTap: () => onNavigateToTab(1),
              ),
              const SizedBox(height: 16),

              // 3. Thunderstorm Safety Alerts
              AppSectionHeader(
                title: 'Thunderstorm Safety Alerts',
                actionLabel: 'View alerts',
                onAction: () => AppRoutes.openWeatherAlerts(context),
              ),
              const SizedBox(height: 6),
              SafetyAlertCard(
                status: storm.alertStatus,
                unit: storm.distanceUnit,
                onAction: () => AppRoutes.openWeatherAlerts(context),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InfoMetricTile(
                      icon: Icons.flash_on_rounded,
                      label: 'Last Flash',
                      value: latest == null
                          ? '—'
                          : AppFormatters.formatDistance(
                              latest.distanceKm,
                              storm.distanceUnit,
                            ),
                      accentColor: latest == null
                          ? colors.secondary
                          : palette.foregroundFor(latest.riskLevel),
                      onTap: () => onNavigateToTab(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InfoMetricTile(
                      icon: Icons.umbrella_rounded,
                      label: 'Kit Ready',
                      value: '${preparedness.readinessPercent}%',
                      accentColor: preparedness.readinessPercent >= 80
                          ? palette.safe
                          : colors.secondary,
                      onTap: onOpenKit,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AllClearCountdownCard(
                remainingSeconds: storm.allClearRemainingSeconds,
                isRunning: storm.isAllClearRunning,
                onStartOrReset: () => storm.startOrResetAllClearTimer(),
                onPause: () => storm.pauseAllClearTimer(),
                onResume: () => storm.resumeAllClearTimer(),
              ),
              const SizedBox(height: 20),

              // 4. Situation-Wise Safety Guidance
              AppSectionHeader(
                title: 'Where Are You Right Now?',
                actionLabel: 'All guides',
                onAction: () => onNavigateToTab(2),
              ),
              const SizedBox(height: 6),
              SituationGuidanceSection(
                onOpenGuide: (guide) => AppRoutes.openGuideDetail(context, guide),
              ),
              const SizedBox(height: 20),

              // 5. Quick Safety Tips
              AppSectionHeader(
                title: 'Quick Safety Tips',
                actionLabel: 'Learn more',
                onAction: () => AppRoutes.openAwareness(context),
              ),
              const SizedBox(height: 6),
              QuickTipsCarousel(
                onOpenGuide: (guide) => AppRoutes.openGuideDetail(context, guide),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => AppRoutes.openDosAndDonts(context),
                  icon: const Icon(Icons.fact_check_rounded, size: 18),
                  label: const Text('View Full Do’s & Don’ts'),
                ),
              ),
              const SizedBox(height: 20),

              // 5. Emergency Contacts
              AppSectionHeader(
                title: 'Emergency Contacts',
                actionLabel: 'Manage',
                onAction: () => onNavigateToTab(3),
              ),
              const SizedBox(height: 6),
              DashboardContactsStrip(contacts: dashboardContacts),
              const SizedBox(height: 20),

              // 6. Quick Navigation Hub
              const AppSectionHeader(title: 'Quick Navigation'),
              const SizedBox(height: 6),
              QuickActionGrid(
                actions: [
                  QuickActionData(
                    icon: Icons.thunderstorm_rounded,
                    label: 'Distance Tool',
                    subtitle: 'Flash-to-bang timer',
                    color: AppColors.skyPrimary,
                    onTap: () => onNavigateToTab(1),
                  ),
                  QuickActionData(
                    icon: Icons.menu_book_rounded,
                    label: 'Safety Guides',
                    subtitle: 'Offline storm tips',
                    color: AppColors.navyPrimary,
                    onTap: () => onNavigateToTab(2),
                  ),
                  QuickActionData(
                    icon: Icons.checklist_rounded,
                    label: 'Storm Kit',
                    subtitle: '${preparedness.completedCount}/${preparedness.totalCount} ready',
                    color: AppColors.safe,
                    onTap: onOpenKit,
                  ),
                  QuickActionData(
                    icon: Icons.shield_rounded,
                    label: 'Emergency SOS',
                    subtitle: 'Strobe & helplines',
                    color: palette.critical,
                    onTap: () => onNavigateToTab(3),
                  ),
                ],
              ),

              if (latest != null) ...[
                const SizedBox(height: 20),
                AppSectionHeader(
                  title: 'Latest Lightning Reading',
                  actionLabel: 'View all',
                  onAction: () => onNavigateToTab(1),
                ),
                const SizedBox(height: 6),
                ReadingListTile(reading: latest, unit: storm.distanceUnit),
              ],
              ],
            ),
          );
        },
      ),
    );
  }
}
