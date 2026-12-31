import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/storm_safety_data.dart';
import '../models/emergency_contact.dart';
import '../providers/storm_scope.dart';
import '../routes/app_routes.dart';
import '../utils/validators.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/confirm_action_dialog.dart';
import '../widgets/common/empty_state_view.dart';
import '../widgets/emergency/emergency_contact_card.dart';
import '../widgets/emergency/emergency_sos_panel.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _copyNumber(BuildContext context, EmergencyContact contact) async {
    await Clipboard.setData(ClipboardData(text: contact.phone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${contact.name}: ${contact.phone}')),
    );
  }

  Future<void> _openSosBeacon(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const _SosBeaconScreen(),
      ),
    );
  }

  Future<void> _showContactDialog(
    BuildContext context, {
    EmergencyContact? existing,
  }) async {
    final contacts = StormScope.of(context).contacts;
    await showDialog<void>(
      context: context,
      builder: (_) => _ContactFormDialog(
        existing: existing,
        onSave: (name, phone, relation) async {
          if (existing == null) {
            await contacts.addContact(
              name: name,
              phone: phone,
              relation: relation,
            );
          } else {
            await contacts.updateContact(
              existing.copyWith(
                name: name.trim(),
                phone: phone.trim(),
                relation: relation.trim().isEmpty ? 'Emergency Contact' : relation.trim(),
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _confirmDeleteContact(
    BuildContext context,
    EmergencyContact contact,
  ) async {
    final confirmed = await showConfirmActionDialog(
      context: context,
      title: 'Delete contact?',
      message: 'Remove "${contact.name}" from your saved emergency contacts?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await StormScope.of(context).contacts.deleteContact(contact.id);
  }

  @override
  Widget build(BuildContext context) {
    final contacts = StormScope.of(context).contacts;
    final firstAidGuide = StormSafetyData.guides.firstWhere(
      (guide) => guide.id == 'first-aid',
      orElse: () => StormSafetyData.guides.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shield_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Emergency & SOS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add contact',
        onPressed: () => _showContactDialog(context),
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
      body: ListenableBuilder(
        listenable: contacts,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              EmergencySosPanel(
                onOpenBeacon: () => _openSosBeacon(context),
                onOpenFirstAid: () => AppRoutes.openGuideDetail(context, firstAidGuide),
              ),
              const SizedBox(height: 14),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.medical_services_rounded,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  title: const Text(
                    'Emergency Kit Checklist',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Water, torch, batteries, first-aid, meds & power banks'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => AppRoutes.openEmergencyKit(context),
                ),
              ),
              const SizedBox(height: 18),
              AppSectionHeader(
                title: 'Personal Emergency Contacts',
                actionLabel: 'Add',
                onAction: () => _showContactDialog(context),
              ),
              const SizedBox(height: 6),
              if (contacts.personalContacts.isEmpty)
                Card(
                  child: EmptyStateView(
                    icon: Icons.contact_phone_outlined,
                    title: 'No personal contacts yet',
                    subtitle:
                        'Store family, neighbor, or doctor numbers offline so they are ready during an outage.',
                    actionLabel: 'Add first contact',
                    onAction: () => _showContactDialog(context),
                  ),
                )
              else
                ...contacts.personalContacts.map(
                  (contact) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EmergencyContactCard(
                      contact: contact,
                      onCopy: () => _copyNumber(context, contact),
                      onEdit: () => _showContactDialog(context, existing: contact),
                      onDelete: () => _confirmDeleteContact(context, contact),
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              const AppSectionHeader(title: 'Official Helplines (Offline)'),
              const SizedBox(height: 6),
              ...contacts.presetHelplines.map(
                (contact) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: EmergencyContactCard(
                    contact: contact,
                    onCopy: () => _copyNumber(context, contact),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tip: Tap the copy icon to copy any number directly to your phone dialer.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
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

class _ContactFormDialog extends StatefulWidget {
  const _ContactFormDialog({
    required this.onSave,
    this.existing,
  });

  final EmergencyContact? existing;
  final Future<void> Function(String name, String phone, String relation) onSave;

  @override
  State<_ContactFormDialog> createState() => _ContactFormDialogState();
}

class _ContactFormDialogState extends State<_ContactFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _relationController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _phoneController = TextEditingController(text: widget.existing?.phone ?? '');
    _relationController = TextEditingController(text: widget.existing?.relation ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _relationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    return AlertDialog(
      title: Text(isNew ? 'Add Emergency Contact' : 'Edit Contact'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => AppValidators.requiredText(v, fieldName: 'Name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: AppValidators.phoneNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _relationController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Relation / Role',
                  hintText: 'e.g., Family, Neighbor, Doctor',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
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
              _nameController.text,
              _phoneController.text,
              _relationController.text,
            );
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: Text(isNew ? 'Save' : 'Update'),
        ),
      ],
    );
  }
}

/// Full-screen offline SOS Morse strobe beacon (... --- ...).
class _SosBeaconScreen extends StatefulWidget {
  const _SosBeaconScreen();

  @override
  State<_SosBeaconScreen> createState() => _SosBeaconScreenState();
}

class _SosBeaconScreenState extends State<_SosBeaconScreen> {
  // Alternating ON/OFF durations in milliseconds for Morse "... --- ..."
  static const List<int> _morseDurationsMs = [
    220, 220, 220, 220, 220, 480, // S: dot dot dot
    650, 220, 650, 220, 650, 480, // O: dash dash dash
    220, 220, 220, 220, 220, 1200, // S: dot dot dot + pause
  ];

  Timer? _timer;
  int _stepIndex = 0;
  bool _isFlashing = true;
  bool _isLit = false;

  @override
  void initState() {
    super.initState();
    _scheduleNextStep();
  }

  void _scheduleNextStep() {
    _timer?.cancel();
    if (!_isFlashing || !mounted) return;
    final litNow = _stepIndex.isEven;
    final durationMs = _morseDurationsMs[_stepIndex];
    setState(() => _isLit = litNow);
    _timer = Timer(Duration(milliseconds: durationMs), () {
      if (!mounted || !_isFlashing) return;
      _stepIndex = (_stepIndex + 1) % _morseDurationsMs.length;
      _scheduleNextStep();
    });
  }

  void _toggleStrobe() {
    setState(() {
      _isFlashing = !_isFlashing;
      if (!_isFlashing) {
        _timer?.cancel();
        _isLit = false;
      } else {
        _stepIndex = 0;
        _scheduleNextStep();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isLit ? Colors.white : const Color(0xFF140909);
    final fgColor = _isLit ? const Color(0xFF7F1D1D) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 12,
              right: 12,
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: fgColor.withValues(alpha: 0.16),
                  foregroundColor: fgColor,
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'SOS',
                      style: TextStyle(
                        color: fgColor,
                        fontSize: 72,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• • •   — — —   • • •',
                      style: TextStyle(
                        color: fgColor.withValues(alpha: 0.85),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _isFlashing ? const Color(0xFFDC2626) : Colors.white,
                        foregroundColor: _isFlashing ? Colors.white : Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      ),
                      onPressed: _toggleStrobe,
                      icon: Icon(_isFlashing ? Icons.pause : Icons.play_arrow),
                      label: Text(_isFlashing ? 'Pause Beacon' : 'Resume Beacon'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Increase screen brightness for maximum visibility.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: fgColor.withValues(alpha: 0.78),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
