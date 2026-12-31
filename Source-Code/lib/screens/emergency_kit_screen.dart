import 'package:material_ui/material_ui.dart';

import '../core/enums/storm_enums.dart';
import '../models/checklist_item.dart';
import '../providers/storm_scope.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/confirm_action_dialog.dart';
import '../widgets/common/empty_state_view.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/onboarding/onboarding_illustration.dart';

/// Dedicated Emergency Kit page listing essential thunderstorm supplies
/// (drinking water, torch, batteries, first-aid supplies, medicines, power banks)
/// with interactive checkboxes and offline readiness tracking.
class EmergencyKitScreen extends StatelessWidget {
  const EmergencyKitScreen({super.key});

  IconData _iconForItem(ChecklistItem item) {
    final lower = item.title.toLowerCase();
    if (lower.contains('water')) return Icons.water_drop_rounded;
    if (lower.contains('torch') || lower.contains('flashlight')) {
      return Icons.flashlight_on_rounded;
    }
    if (lower.contains('batteries')) return Icons.battery_full_rounded;
    if (lower.contains('first-aid') || lower.contains('first aid')) {
      return Icons.medical_services_rounded;
    }
    if (lower.contains('medicine')) return Icons.medication_rounded;
    if (lower.contains('power bank') || lower.contains('charging')) {
      return Icons.battery_charging_full_rounded;
    }
    if (lower.contains('radio')) return Icons.radio_rounded;
    if (lower.contains('whistle') || lower.contains('blanket')) {
      return Icons.campaign_rounded;
    }
    return Icons.inventory_2_rounded;
  }

  Future<void> _showAddKitItemDialog(BuildContext context) async {
    final preparedness = StormScope.of(context).preparedness;
    await showDialog<void>(
      context: context,
      builder: (_) => _AddKitItemDialog(
        onSave: (title, note) => preparedness.addCustomItem(
          title: title,
          subtitle: note,
          category: ChecklistCategory.emergencyKit,
        ),
      ),
    );
  }

  Future<void> _confirmResetKit(BuildContext context) async {
    final preparedness = StormScope.of(context).preparedness;
    final confirmed = await showConfirmActionDialog(
      context: context,
      title: 'Reset emergency kit checks?',
      message: 'Uncheck all emergency kit items so you can inspect and restock your bag.',
      confirmLabel: 'Reset',
    );
    if (!confirmed || !context.mounted) return;
    await preparedness.resetCategoryChecks(ChecklistCategory.emergencyKit);
  }

  @override
  Widget build(BuildContext context) {
    final preparedness = StormScope.of(context).preparedness;
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.medical_services_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Emergency Kit',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Reset kit checks',
            onPressed: () => _confirmResetKit(context),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddKitItemDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add supply'),
      ),
      body: ListenableBuilder(
        listenable: preparedness,
        builder: (context, _) {
          final items = preparedness.emergencyKitItems;
          final completed = preparedness.kitCompletedCount;
          final total = preparedness.kitTotalCount;
          final percent = preparedness.kitReadinessPercent;
          final isComplete = total > 0 && completed == total;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Navy-to-sky hero banner with progress bar
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.navyDeep, Color(0xFF0E4F88), AppColors.skyPrimary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navyDeep.withValues(alpha: 0.2),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const OnboardingIllustration(
                          type: OnboardingIllustrationType.preparedness,
                          size: 96,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StatusBadge(
                                label: isComplete ? 'Kit Complete' : '$completed / $total Packed',
                                foregroundColor: isComplete ? const Color(0xFF4ADE80) : AppColors.skySoft,
                                backgroundColor: Colors.white.withValues(alpha: 0.14),
                                icon: isComplete
                                    ? Icons.check_circle_rounded
                                    : Icons.inventory_2_rounded,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$percent% Ready',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                isComplete
                                    ? 'Your essential storm supplies are packed and ready.'
                                    : 'Tick off each item as you pack your emergency bag.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.84),
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: preparedness.kitProgress,
                        minHeight: 9,
                        color: isComplete ? const Color(0xFF4ADE80) : AppColors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              AppSectionHeader(
                title: 'Essential Items ($completed/$total)',
              ),
              const SizedBox(height: 8),

              if (items.isEmpty)
                const Card(
                  child: EmptyStateView(
                    icon: Icons.inventory_2_outlined,
                    title: 'No kit items listed',
                    subtitle: 'Tap "Add supply" to build your emergency storm bag.',
                  ),
                )
              else
                ...items.map((item) {
                  final icon = _iconForItem(item);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => preparedness.toggleItem(item.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          child: Row(
                            children: [
                              Checkbox(
                                value: item.isCompleted,
                                onChanged: (_) => preparedness.toggleItem(item.id),
                                activeColor: const Color(0xFF15803D),
                              ),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: item.isCompleted
                                      ? palette.safeContainer
                                      : colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  icon,
                                  size: 20,
                                  color: item.isCompleted
                                      ? const Color(0xFF15803D)
                                      : AppColors.skyPrimary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        decoration:
                                            item.isCompleted ? TextDecoration.lineThrough : null,
                                        color: item.isCompleted
                                            ? colors.onSurfaceVariant
                                            : colors.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (item.isCustom)
                                IconButton(
                                  tooltip: 'Remove item',
                                  onPressed: () => preparedness.deleteItem(item.id),
                                  icon: Icon(Icons.close_rounded, color: colors.onSurfaceVariant),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 10),
              Card(
                color: colors.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline_rounded, color: colors.secondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Store items inside a waterproof bag near an exit and check battery & medicine expiry dates every 6 months.',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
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

class _AddKitItemDialog extends StatefulWidget {
  const _AddKitItemDialog({required this.onSave});

  final Future<void> Function(String title, String note) onSave;

  @override
  State<_AddKitItemDialog> createState() => _AddKitItemDialogState();
}

class _AddKitItemDialogState extends State<_AddKitItemDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Emergency Supply'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Supply name',
                hintText: 'e.g., Dry snacks or rain poncho',
              ),
              validator: AppValidators.checklistTitle,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g., Enough for 2 days',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            await widget.onSave(_titleController.text, _noteController.text);
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
