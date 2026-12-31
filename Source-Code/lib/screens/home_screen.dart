import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/storm_safety_data.dart';
import '../providers/storm_scope.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/info_metric_tile.dart';
import '../widgets/safety/quick_action_grid.dart';
import '../widgets/storm/all_clear_countdown_card.dart';
import '../widgets/storm/reading_list_tile.dart';
import '../widgets/storm/risk_status_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateToTab,
  });

  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    final scope = StormScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppConstants.appName,
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(
              AppConstants.appTagline,
              style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => AppRoutes.openSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([scope.storm, scope.preparedness]),
        builder: (context, _) {
          final storm = scope.storm;
          final preparedness = scope.preparedness;
          final latest = storm.latestReading;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              RiskStatusBanner(
                status: storm.alertStatus,
                unit: storm.distanceUnit,
                onTrackNow: () => onNavigateToTab(1),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: InfoMetricTile(
                      icon: Icons.bolt,
                      label: 'Last Flash',
                      value: latest == null
                          ? '—'
                          : AppFormatters.formatDistance(
                              latest.distanceKm,
                              storm.distanceUnit,
                            ),
                      accentColor: latest == null
                          ? colors.primary
                          : palette.foregroundFor(latest.riskLevel),
                      onTap: () => onNavigateToTab(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InfoMetricTile(
                      icon: Icons.checklist_rounded,
                      label: 'Kit Ready',
                      value: '${preparedness.readinessPercent}%',
                      accentColor: preparedness.readinessPercent >= 80
                          ? palette.safe
                          : palette.caution,
                      onTap: () => onNavigateToTab(3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AllClearCountdownCard(
                remainingSeconds: storm.allClearRemainingSeconds,
                isRunning: storm.isAllClearRunning,
                onStartOrReset: () => storm.startOrResetAllClearTimer(),
                onPause: () => storm.pauseAllClearTimer(),
                onResume: () => storm.resumeAllClearTimer(),
              ),
              const SizedBox(height: 18),
              const AppSectionHeader(title: 'Quick Actions'),
              const SizedBox(height: 8),
              QuickActionGrid(
                actions: [
                  QuickActionData(
                    icon: Icons.timer_outlined,
                    label: 'Distance Tool',
                    subtitle: 'Flash-to-bang timer',
                    color: colors.primary,
                    onTap: () => onNavigateToTab(1),
                  ),
                  QuickActionData(
                    icon: Icons.menu_book_outlined,
                    label: 'Safety Guides',
                    subtitle: 'Indoor & outdoor rules',
                    color: palette.safe,
                    onTap: () => onNavigateToTab(2),
                  ),
                  QuickActionData(
                    icon: Icons.checklist_outlined,
                    label: 'Storm Kit',
                    subtitle: '${preparedness.completedCount}/${preparedness.totalCount} ready',
                    color: palette.caution,
                    onTap: () => onNavigateToTab(3),
                  ),
                  QuickActionData(
                    icon: Icons.sos,
                    label: 'Emergency SOS',
                    subtitle: 'Strobe & helplines',
                    color: palette.critical,
                    onTap: () => onNavigateToTab(4),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Card(
                color: colors.secondaryContainer.withValues(alpha: 0.45),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lightbulb_outline, color: colors.onSecondaryContainer),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Golden Thunderstorm Rule',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppConstants.goldenRule,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSecondaryContainer,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 32),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () => AppRoutes.openGuideDetail(
                                context,
                                StormSafetyData.guides.first,
                              ),
                              child: const Text('Read indoor shelter guide →'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (latest != null) ...[
                const SizedBox(height: 18),
                AppSectionHeader(
                  title: 'Latest Lightning Reading',
                  actionLabel: 'View all',
                  onAction: () => onNavigateToTab(1),
                ),
                const SizedBox(height: 6),
                ReadingListTile(reading: latest, unit: storm.distanceUnit),
              ],
            ],
          );
        },
      ),
    );
  }
}
