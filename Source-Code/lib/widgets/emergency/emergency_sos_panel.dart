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
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navyDeep, Color(0xFF0E4F88)],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.skyBright.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.emergency_rounded, color: AppColors.white, size: 28),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency Signaling',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '100% offline • No cell signal needed',
                      style: TextStyle(color: AppColors.skySoft, fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Flash a bright Morse SOS strobe (... --- ...) during power outages or outdoor emergencies, or review lightning-strike first aid steps.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onOpenBeacon,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.navyDeep,
                ),
                icon: const Icon(Icons.flashlight_on_rounded),
                label: const Text('SOS Strobe'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenFirstAid,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.white,
                  side: BorderSide(color: AppColors.skySoft.withValues(alpha: 0.7)),
                ),
                icon: const Icon(Icons.medical_services_rounded),
                label: const Text('First Aid Guide'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
