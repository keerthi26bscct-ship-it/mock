import 'package:material_ui/material_ui.dart';

import '../../models/emergency_contact.dart';
import '../common/status_badge.dart';

class EmergencyContactCard extends StatelessWidget {
  const EmergencyContactCard({
    super.key,
    required this.contact,
    required this.onCopy,
    this.onEdit,
    this.onDelete,
  });

  final EmergencyContact contact;
  final VoidCallback onCopy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: contact.isPreset
                    ? colors.errorContainer
                    : colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                contact.isPreset ? Icons.support_agent : Icons.person_outline,
                color: contact.isPreset
                    ? colors.onErrorContainer
                    : colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          contact.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (contact.isPreset) ...[
                        const SizedBox(width: 6),
                        StatusBadge(
                          label: 'Helpline',
                          foregroundColor: colors.error,
                          backgroundColor: colors.errorContainer,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.relation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    contact.phone,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Copy phone number',
              onPressed: onCopy,
              icon: Icon(Icons.copy_rounded, color: colors.primary),
            ),
            if (!contact.isPreset && onEdit != null)
              IconButton(
                tooltip: 'Edit contact',
                onPressed: onEdit,
                icon: Icon(Icons.edit_outlined, color: colors.onSurfaceVariant),
              ),
            if (!contact.isPreset && onDelete != null)
              IconButton(
                tooltip: 'Delete contact',
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline, color: colors.error),
              ),
          ],
        ),
      ),
    );
  }
}
