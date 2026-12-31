import 'package:material_ui/material_ui.dart';

import '../core/enums/storm_enums.dart';
import '../providers/storm_scope.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/confirm_action_dialog.dart';
import '../widgets/common/empty_state_view.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/storm/distance_trend_chart.dart';
import '../widgets/storm/flash_bang_timer_card.dart';
import '../widgets/storm/reading_list_tile.dart';

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  double _manualDelaySeconds = 15.0;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _logReading(double seconds) async {
    final scope = StormScope.of(context);
    final storm = scope.storm;
    final reading = await storm.logReading(
      delaySeconds: seconds,
      note: _noteController.text,
    );
    _noteController.clear();
    if (reading.delaySeconds <= 30) {
      await scope.notifications.sendSafetyReminder(
        id: 2005,
        title: 'Thunderstorm Nearby — Seek Shelter',
        body:
            'Lightning measured at ${AppFormatters.formatDistance(reading.distanceKm, storm.distanceUnit)}. Stay indoors and wait 30 min after the last thunder.',
      );
    }
    if (!mounted) return;
    final message = reading.delaySeconds <= 30
        ? 'Logged ${AppFormatters.formatDistance(reading.distanceKm, storm.distanceUnit)} — 30:00 shelter timer reset!'
        : 'Logged ${AppFormatters.formatDistance(reading.distanceKm, storm.distanceUnit)} (${reading.riskLevel.label}).';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _stopAndSave() async {
    final scope = StormScope.of(context);
    final storm = scope.storm;
    final reading = await storm.markThunderHeard(note: _noteController.text);
    _noteController.clear();
    if (reading != null && reading.delaySeconds <= 30) {
      await scope.notifications.sendSafetyReminder(
        id: 2005,
        title: 'Thunderstorm Nearby — Seek Shelter',
        body:
            'Lightning measured at ${AppFormatters.formatDistance(reading.distanceKm, storm.distanceUnit)}. Stay indoors and wait 30 min after the last thunder.',
      );
    }
    if (!mounted || reading == null) return;
    final message = reading.delaySeconds <= 30
        ? 'Saved ${AppFormatters.formatDistance(reading.distanceKm, storm.distanceUnit)} — seek shelter & wait 30 min.'
        : 'Saved ${AppFormatters.formatDistance(reading.distanceKm, storm.distanceUnit)}.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmClearHistory() async {
    final confirmed = await showConfirmActionDialog(
      context: context,
      title: 'Clear reading history?',
      message: 'All saved flash-to-bang lightning readings will be permanently removed from this device.',
      confirmLabel: 'Clear All',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await StormScope.of(context).storm.clearReadings();
  }

  @override
  Widget build(BuildContext context) {
    final storm = StormScope.of(context).storm;
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.thunderstorm_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Lightning Tracker',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: storm,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                avatar: const Icon(Icons.straighten, size: 16),
                label: Text(storm.distanceUnit.symbol.toUpperCase()),
                onPressed: () {
                  final next = storm.distanceUnit == DistanceUnit.kilometers
                      ? DistanceUnit.miles
                      : DistanceUnit.kilometers;
                  storm.setDistanceUnit(next);
                },
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: storm,
        builder: (context, _) {
          final manualRisk = storm.classifyDelay(_manualDelaySeconds);
          final manualKm = storm.delayToKilometers(_manualDelaySeconds);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              FlashBangTimerCard(
                isRunning: storm.isStopwatchRunning,
                elapsedSeconds: storm.elapsedSeconds,
                previewDistanceKm: storm.previewDistanceKm,
                previewRisk: storm.classifyDelay(
                  storm.isStopwatchRunning ? storm.elapsedSeconds : _manualDelaySeconds,
                ),
                unit: storm.distanceUnit,
                onStart: storm.startFlashTimer,
                onStopAndLog: _stopAndSave,
                onCancel: storm.cancelFlashTimer,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.tune, color: colors.primary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Manual Delay Calculator',
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          StatusBadge(
                            label: manualRisk.shortLabel,
                            foregroundColor: palette.foregroundFor(manualRisk),
                            backgroundColor: palette.containerFor(manualRisk),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Delay: ${AppFormatters.formatSeconds(_manualDelaySeconds)}',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '≈ ${AppFormatters.formatDistance(manualKm, storm.distanceUnit)}',
                            style: textTheme.titleSmall?.copyWith(
                              color: palette.foregroundFor(manualRisk),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _manualDelaySeconds,
                        min: 1.0,
                        max: 60.0,
                        divisions: 59,
                        label: '${_manualDelaySeconds.round()} s',
                        onChanged: (value) => setState(() => _manualDelaySeconds = value),
                      ),
                      TextField(
                        controller: _noteController,
                        textInputAction: TextInputAction.done,
                        maxLength: 80,
                        decoration: const InputDecoration(
                          labelText: 'Optional note (e.g., West horizon, loud boom)',
                          counterText: '',
                          prefixIcon: Icon(Icons.edit_note),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: () => _logReading(_manualDelaySeconds),
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Log Manual Reading'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DistanceTrendChart(
                readings: storm.readings,
                unit: storm.distanceUnit,
                trend: storm.currentTrend,
              ),
              const SizedBox(height: 18),
              AppSectionHeader(
                title: 'Recent Readings (${storm.readings.length})',
                actionLabel: storm.readings.isNotEmpty ? 'Clear all' : null,
                onAction: storm.readings.isNotEmpty ? _confirmClearHistory : null,
              ),
              const SizedBox(height: 8),
              if (storm.readings.isEmpty)
                const Card(
                  child: EmptyStateView(
                    icon: Icons.bolt_outlined,
                    title: 'No lightning readings yet',
                    subtitle:
                        'Use the stopwatch above or log a manual delay to estimate strike distance and track storm movement.',
                  ),
                )
              else
                ...storm.readings.map(
                  (reading) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReadingListTile(
                      reading: reading,
                      unit: storm.distanceUnit,
                      onDelete: () => storm.deleteReading(reading.id),
                    ),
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
