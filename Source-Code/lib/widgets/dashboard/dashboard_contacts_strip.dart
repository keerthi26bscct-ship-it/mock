import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/emergency_contact.dart';
import '../../theme/app_colors.dart';

/// Compact dashboard list showing top emergency contacts with one-tap copy.
class DashboardContactsStrip extends StatelessWidget {
  const DashboardContactsStrip({
    super.key,
    required this.contacts,
  });

  final List<EmergencyContact> contacts;

  Future<void> _copy(BuildContext context, EmergencyContact contact) async {
    await Clipboard.setData(ClipboardData(text: contact.phone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${contact.name}: ${contact.phone}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final displayed = contacts.take(3).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: List.generate(displayed.length, (index) {
          final contact = displayed[index];
          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    contact.isPreset ? Icons.support_agent_rounded : Icons.person_rounded,
                    color: AppColors.skyPrimary,
                    size: 21,
                  ),
                ),
                title: Text(
                  contact.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${contact.phone} • ${contact.relation}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                trailing: IconButton.filledTonal(
                  tooltip: 'Copy ${contact.phone}',
                  style: IconButton.styleFrom(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.primary,
                  ),
                  onPressed: () => _copy(context, contact),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                ),
              ),
              if (index < displayed.length - 1)
                const Divider(indent: 72, endIndent: 16),
            ],
          );
        }),
      ),
    );
  }
}
