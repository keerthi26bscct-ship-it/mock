import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class EmergencySosPanel extends StatelessWidget {
  const EmergencySosPanel({
    super.key,
    required this.onOpenBeacon,
    required this.onOpenFirstAid,
  });

  final VoidCallback onOpenBeacon;
  final VoidCallback onOpenFirstAid;

  @override
  Widget build(BuildContext context) {
    final palette = context.stormColors;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF991B1B), Color(0xFFDC2626)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.sos, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency Signaling',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Works offline — no mobile signal required',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Use the full-screen Morse SOS strobe (... --- ...) to signal rescuers in dark power outages or stranded conditions.',
            style: TextStyle(color: Colors.white, fontSize: 13.5, height: 1.4),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onOpenBeacon,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: palette.critical,
                ),
                icon: const Icon(Icons.flashlight_on),
                label: const Text('Launch SOS Strobe'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenFirstAid,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                ),
                icon: const Icon(Icons.medical_services_outlined),
                label: const Text('Strike First Aid'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
