import 'package:material_ui/material_ui.dart';

import 'checklist_screen.dart';
import 'guides_screen.dart';

/// Combined Safety hub hosting both Offline Guides and the Preparedness Kit
/// under a single simple navigation tab with a clean pill switcher.
class SafetyHubScreen extends StatefulWidget {
  const SafetyHubScreen({
    super.key,
    this.initialSection = 0,
  });

  /// 0 = Safety Guides, 1 = Preparedness Kit
  final int initialSection;

  @override
  State<SafetyHubScreen> createState() => _SafetyHubScreenState();
}

class _SafetyHubScreenState extends State<SafetyHubScreen> {
  late int _section;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
  }

  @override
  void didUpdateWidget(covariant SafetyHubScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSection != widget.initialSection) {
      _section = widget.initialSection;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.umbrella_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Storm Safety',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(62),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                children: [
                  _HubTabButton(
                    label: 'Safety Guides',
                    icon: Icons.menu_book_rounded,
                    selected: _section == 0,
                    onTap: () => setState(() => _section = 0),
                  ),
                  _HubTabButton(
                    label: 'Storm Kit',
                    icon: Icons.checklist_rounded,
                    selected: _section == 1,
                    onTap: () => setState(() => _section = 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: IndexedStack(
        index: _section,
        children: const [
          GuidesScreen(embedded: true),
          ChecklistScreen(embedded: true),
        ],
      ),
    );
  }
}

class _HubTabButton extends StatelessWidget {
  const _HubTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: Material(
        color: selected ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected ? colors.onPrimary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? colors.onPrimary : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
