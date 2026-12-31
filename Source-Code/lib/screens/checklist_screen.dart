import 'package:material_ui/material_ui.dart';

import '../core/enums/storm_enums.dart';
import '../providers/storm_scope.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/common/confirm_action_dialog.dart';
import '../widgets/common/empty_state_view.dart';
import '../widgets/safety/checklist_item_tile.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  Future<void> _showAddItemDialog(BuildContext context) async {
    final preparedness = StormScope.of(context).preparedness;
    final initialCategory = preparedness.selectedCategory == ChecklistCategory.all
        ? ChecklistCategory.emergencyKit
        : preparedness.selectedCategory;

    await showDialog<void>(
      context: context,
      builder: (_) => _AddChecklistItemDialog(
        initialCategory: initialCategory,
        onSave: (title, subtitle, category) => preparedness.addCustomItem(
          title: title,
          subtitle: subtitle,
          category: category,
        ),
      ),
    );
  }

  Future<void> _confirmResetChecks(BuildContext context) async {
    final confirmed = await showConfirmActionDialog(
      context: context,
      title: 'Uncheck all items?',
      message: 'This clears completion marks so you can re-verify your storm kit for the next alert.',
      confirmLabel: 'Reset',
    );
    if (!confirmed || !context.mounted) return;
    await StormScope.of(context).preparedness.resetChecks();
  }

  @override
  Widget build(BuildContext context) {
    final preparedness = StormScope.of(context).preparedness;
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparedness Kit', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Uncheck all items',
            onPressed: () => _confirmResetChecks(context),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
      body: ListenableBuilder(
        listenable: preparedness,
        builder: (context, _) {
          final items = preparedness.filteredItems;
          final percent = preparedness.readinessPercent;
          final progressColor = percent >= 80
              ? palette.safe
              : percent >= 40
                  ? palette.caution
                  : colors.primary;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Storm Readiness',
                                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${preparedness.completedCount} of ${preparedness.totalCount} items complete',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '$percent%',
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: progressColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: preparedness.readinessProgress,
                          minHeight: 10,
                          color: progressColor,
                          backgroundColor: colors.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ChecklistCategory.values.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category.label),
                        selected: preparedness.selectedCategory == category,
                        onSelected: (_) => preparedness.setCategory(category),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
              if (items.isEmpty)
                const Card(
                  child: EmptyStateView(
                    icon: Icons.inventory_2_outlined,
                    title: 'No items in this category',
                    subtitle: 'Tap "Add item" below to customize your storm readiness list.',
                  ),
                )
              else
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ChecklistItemTile(
                      item: item,
                      onToggle: () => preparedness.toggleItem(item.id),
                      onDelete: item.isCustom ? () => preparedness.deleteItem(item.id) : null,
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

class _AddChecklistItemDialog extends StatefulWidget {
  const _AddChecklistItemDialog({
    required this.initialCategory,
    required this.onSave,
  });

  final ChecklistCategory initialCategory;
  final Future<void> Function(String title, String subtitle, ChecklistCategory category) onSave;

  @override
  State<_AddChecklistItemDialog> createState() => _AddChecklistItemDialogState();
}

class _AddChecklistItemDialogState extends State<_AddChecklistItemDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late ChecklistCategory _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Checklist Item'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Item or task name',
                  hintText: 'e.g., Spare phone charger',
                ),
                validator: AppValidators.checklistTitle,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Short note (optional)',
                  hintText: 'e.g., Keep inside dry pouch',
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Category',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ChecklistCategory.values
                    .where((c) => c != ChecklistCategory.all)
                    .map(
                      (category) => ChoiceChip(
                        label: Text(category.label),
                        selected: _selectedCategory == category,
                        onSelected: (_) => setState(() => _selectedCategory = category),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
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
            await widget.onSave(
              _titleController.text,
              _noteController.text,
              _selectedCategory,
            );
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
