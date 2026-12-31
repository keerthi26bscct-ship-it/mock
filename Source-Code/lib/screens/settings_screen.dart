import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/enums/storm_enums.dart';
import '../providers/preferences_controller.dart';
import '../providers/storm_scope.dart';
import '../routes/app_routes.dart';
import '../services/offline_vault_service.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/common/confirm_action_dialog.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/storm/stormsafe_logo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmResetAll(BuildContext context) async {
    final confirmed = await showConfirmActionDialog(
      context: context,
      title: 'Reset all StormSafe data?',
      message:
          'This clears all saved lightning readings, personal emergency contacts, resets preferences, and restores the default checklist.',
      confirmLabel: 'Reset Data',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final scope = StormScope.of(context);
    await scope.storm.clearReadings();
    await scope.storm.resetAllClearIdle();
    await scope.storm.setDistanceUnit(DistanceUnit.kilometers);
    await scope.theme.setThemeMode(ThemeMode.system);
    await scope.contacts.clearPersonalContacts();
    await scope.preparedness.restoreDefaults();
    await scope.preferences.resetPreferences();
    await scope.weather.clearWeatherData();
    await scope.notifications.setEnabled(false);
    await scope.notifications.setSafetyReminders(true);
    await scope.notifications.setChecklistReminders(true);
    await scope.notifications.setReminderIntervalMinutes(30);
    await OfflineVaultService(scope.storage).syncEssentialData(
      checklistCountOverride: scope.preparedness.totalCount,
      personalContactsCountOverride: 0,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local data has been reset.')),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: colors.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = StormScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.tune_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Settings',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          scope.theme,
          scope.storm,
          scope.notifications,
          scope.preparedness,
          scope.preferences,
        ]),
        builder: (context, _) {
          final notifications = scope.notifications;
          final preparedness = scope.preparedness;
          final prefs = scope.preferences;
          final pendingPreStorm =
              preparedness.preStormTotalCount - preparedness.preStormCompletedCount;
          final pendingKit =
              preparedness.kitTotalCount - preparedness.kitCompletedCount;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // 1. Notification Preferences
              _sectionLabel(context, 'Notification Preferences'),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Icon(
                        notifications.enabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_outlined,
                        color: notifications.enabled
                            ? colors.secondary
                            : colors.onSurfaceVariant,
                      ),
                      title: const Text(
                        'Enable local notifications',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        notifications.enabled
                            ? 'Active for safety & checklist reminders'
                            : 'Turn on to receive Android reminder alerts',
                      ),
                      value: notifications.enabled,
                      onChanged: (value) async {
                        await notifications.setEnabled(value);
                        if (!context.mounted) return;
                        if (notifications.statusMessage != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(notifications.statusMessage!)),
                          );
                        }
                      },
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const Icon(Icons.shield_outlined),
                      title: const Text('Safety reminders'),
                      subtitle: const Text('30-30 all-clear & close lightning alerts'),
                      value: notifications.safetyReminders,
                      onChanged: notifications.enabled
                          ? (value) => notifications.setSafetyReminders(value)
                          : null,
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const Icon(Icons.checklist_rounded),
                      title: const Text('Checklist reminders'),
                      subtitle: const Text('Reminders for incomplete pre-storm & kit items'),
                      value: notifications.checklistReminders,
                      onChanged: notifications.enabled
                          ? (value) => notifications.setChecklistReminders(value)
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reminder interval preference',
                            style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<int>(
                              segments: const [
                                ButtonSegment(value: 15, label: Text('15 min')),
                                ButtonSegment(value: 30, label: Text('30 min')),
                                ButtonSegment(value: 60, label: Text('60 min')),
                              ],
                              selected: {notifications.reminderIntervalMinutes},
                              onSelectionChanged: notifications.enabled
                                  ? (selection) => notifications
                                      .setReminderIntervalMinutes(selection.first)
                                  : null,
                            ),
                          ),
                          if (notifications.enabled) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: () async {
                                    final sent = await notifications.sendTestReminder();
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          sent
                                              ? 'Test notification sent!'
                                              : 'Notifications are available on Android devices.',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.notifications_rounded, size: 17),
                                  label: const Text('Send Test'),
                                ),
                                if (notifications.checklistReminders)
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      final sent = await notifications.sendChecklistReminder(
                                        remainingPreStorm: pendingPreStorm,
                                        remainingKit: pendingKit,
                                      );
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            sent
                                                ? 'Checklist reminder sent!'
                                                : 'Checklist reminders run on Android devices.',
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.checklist_rounded, size: 17),
                                    label: const Text('Checklist Alert'),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 2. Language Selection
              _sectionLabel(context, 'Language Selection'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.translate_rounded, color: colors.secondary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Preferred Language',
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          StatusBadge(
                            label: prefs.language.shortCode,
                            foregroundColor: colors.primary,
                            backgroundColor: colors.primaryContainer,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppLanguage.values.map((lang) {
                          return ChoiceChip(
                            label: Text(lang.label),
                            selected: prefs.language == lang,
                            onSelected: (_) async {
                              await prefs.setLanguage(lang);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Language preference saved: ${lang.label}'),
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your choice is saved locally. Full translated guide packs are planned in a future release.',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 3. Accessibility Options
              _sectionLabel(context, 'Accessibility Options'),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.text_fields_rounded),
                      title: const Text('Larger text size'),
                      subtitle: const Text('Increases reading scale across the app'),
                      value: prefs.largeText,
                      onChanged: (value) => prefs.setLargeText(value),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const Icon(Icons.contrast_rounded),
                      title: const Text('High contrast borders'),
                      subtitle: const Text('Stronger card outlines for outdoor visibility'),
                      value: prefs.highContrast,
                      onChanged: (value) => prefs.setHighContrast(value),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const Icon(Icons.motion_photos_off_outlined),
                      title: const Text('Reduce animations'),
                      subtitle: const Text('Minimizes screen motion & transitions'),
                      value: prefs.reduceMotion,
                      onChanged: (value) => prefs.setReduceMotion(value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4. Appearance & Measurement
              _sectionLabel(context, 'Display & Units'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme mode',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_outlined),
                              label: Text('System'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_outlined),
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_outlined),
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {scope.theme.themeMode},
                          onSelectionChanged: (selection) =>
                              scope.theme.setThemeMode(selection.first),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Distance unit',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<DistanceUnit>(
                          segments: const [
                            ButtonSegment(
                              value: DistanceUnit.kilometers,
                              label: Text('Kilometers (km)'),
                            ),
                            ButtonSegment(
                              value: DistanceUnit.miles,
                              label: Text('Miles (mi)'),
                            ),
                          ],
                          selected: {scope.storm.distanceUnit},
                          onSelectionChanged: (selection) =>
                              scope.storm.setDistanceUnit(selection.first),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 5. Offline Access & Local Storage
              _sectionLabel(context, 'Offline Access & Local Storage'),
              const _OfflineStorageCard(),
              const SizedBox(height: 20),

              // 6. App Information
              _sectionLabel(context, 'App Information'),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const StormSafeLogo(size: 46, showGlow: false),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${AppConstants.appName} v${AppConstants.appVersion}',
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      'Stay Alert. Stay Safe. • Android',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppConstants.disclaimer,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Package ID: com.example.stormsafe\nWeather Data: Open-Meteo & NWS (api.weather.gov)',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      leading: Icon(Icons.auto_awesome_outlined, color: colors.secondary),
                      title: const Text('Replay introduction'),
                      subtitle: const Text('View onboarding awareness & safety slides'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openOnboardingReplay(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 7. Privacy Policy & Data Control
              _sectionLabel(context, 'Privacy Policy & Data'),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.privacy_tip_rounded, color: colors.secondary),
                      title: const Text('Privacy Policy'),
                      subtitle: const Text('Offline storage, location & API usage details'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openPrivacyPolicy(context),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      leading: Icon(Icons.delete_sweep_outlined, color: colors.error),
                      title: const Text('Reset all local data'),
                      subtitle: const Text('Clears readings, contacts & resets preferences'),
                      onTap: () => _confirmResetAll(context),
                    ),
                  ],
                ),
              ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OfflineStorageCard extends StatefulWidget {
  const _OfflineStorageCard();

  @override
  State<_OfflineStorageCard> createState() => _OfflineStorageCardState();
}

class _OfflineStorageCardState extends State<_OfflineStorageCard> {
  bool _saving = false;
  DateTime? _lastManualSync;

  Future<void> _saveSnapshot() async {
    final scope = StormScope.of(context);
    setState(() => _saving = true);
    final status = await OfflineVaultService(scope.storage).syncEssentialData(
      checklistCountOverride: scope.preparedness.totalCount,
      personalContactsCountOverride: scope.contacts.personalContacts.length,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _lastManualSync = status.lastSyncedAt;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Offline safety pack saved to this device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = StormScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    final status = OfflineVaultService(scope.storage).readStatus(
      checklistCountOverride: scope.preparedness.totalCount,
      personalContactsCountOverride: scope.contacts.personalContacts.length,
    );
    final syncedAt = _lastManualSync ?? status.lastSyncedAt;

    return Card(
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
                    color: palette.safeContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.offline_pin_rounded, color: palette.safe, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Essential Offline Safety Pack',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        syncedAt != null
                            ? 'Saved locally • Updated ${AppFormatters.formatClockTime(syncedAt)}'
                            : 'Available offline on this device',
                        style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: 'Offline Ready',
                  foregroundColor: palette.safe,
                  backgroundColor: palette.safeContainer,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Stored locally: ${status.guidesCount} safety guides, '
              '${status.dosCount + status.dontsCount} Do’s & Don’ts rules, '
              '${status.emergencyNumbersCount} official helplines, '
              '${status.checklistCount} checklist items, and '
              '${status.personalContactsCount} saved personal contacts.',
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.42,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _saving ? null : _saveSnapshot,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_done_rounded, size: 18),
                label: Text(_saving ? 'Saving...' : 'Save / Refresh Offline Copy'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
