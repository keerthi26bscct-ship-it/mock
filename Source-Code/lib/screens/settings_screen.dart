import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/enums/storm_enums.dart';
import '../providers/storm_scope.dart';
import '../widgets/common/confirm_action_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmResetAll(BuildContext context) async {
    final confirmed = await showConfirmActionDialog(
      context: context,
      title: 'Reset all StormSafe data?',
      message:
          'This clears all saved lightning readings, personal emergency contacts, and restores the default preparedness checklist.',
      confirmLabel: 'Reset Data',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final scope = StormScope.of(context);
    await scope.storm.clearReadings();
    await scope.storm.resetAllClearIdle();
    await scope.contacts.clearPersonalContacts();
    await scope.preparedness.restoreDefaults();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local data has been reset.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = StormScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([scope.theme, scope.storm]),
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                'Appearance',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Theme mode', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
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
                          onSelectionChanged: (selection) => scope.theme.setThemeMode(selection.first),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Measurement',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Distance unit', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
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
              const SizedBox(height: 18),
              Text(
                'Data & Privacy',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: Icon(Icons.delete_sweep_outlined, color: colors.error),
                  title: const Text('Reset all local data'),
                  subtitle: const Text('Clears readings, contacts & resets checklist'),
                  onTap: () => _confirmResetAll(context),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'About ${AppConstants.appName}',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.shield_outlined, color: colors.primary),
                          const SizedBox(width: 8),
                          Text(
                            '${AppConstants.appName} v${AppConstants.appVersion}',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppConstants.disclaimer,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'All data is stored privately on this device. No account or internet connection is required.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
