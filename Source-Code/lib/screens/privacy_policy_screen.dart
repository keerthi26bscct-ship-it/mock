import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../theme/app_colors.dart';

class _PolicySection {
  const _PolicySection({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

/// Clear, plain-language Privacy Policy explaining StormSafe's offline-first
/// data handling, optional permissions, and external weather API requests.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const List<_PolicySection> _sections = [
    _PolicySection(
      icon: Icons.devices_rounded,
      title: 'Local On-Device Storage',
      body:
          'StormSafe stores your saved checklists, lightning reading logs, personal emergency contacts, theme settings, language preference, and offline safety pack strictly on your own device using SharedPreferences. We do not create user accounts or upload your personal data to any cloud server.',
    ),
    _PolicySection(
      icon: Icons.location_on_rounded,
      title: 'Location Permission (Optional)',
      body:
          'StormSafe always asks inside the app before requesting Android location permission. If you choose "Allow Location", approximate coordinates are used solely to fetch local weather conditions and official alerts where available. You may deny location access and pick any city manually at any time.',
    ),
    _PolicySection(
      icon: Icons.cloud_outlined,
      title: 'Weather & Official Alert APIs',
      body:
          'When you request live weather or city search online, coordinates or your city search term are sent directly to Open-Meteo (api.open-meteo.com / geocoding-api.open-meteo.com) and, for official alert checks, the US National Weather Service (api.weather.gov). No advertising IDs or personal profiles are attached.',
    ),
    _PolicySection(
      icon: Icons.notifications_active_rounded,
      title: 'Local Notifications',
      body:
          'Safety and checklist reminders are generated locally on your Android device only after you enable notifications in Settings. You can turn them off at any time to immediately cancel active reminders.',
    ),
    _PolicySection(
      icon: Icons.analytics_outlined,
      title: 'No Tracking or Ads',
      body:
          'StormSafe contains no third-party advertising networks, no behavioral analytics SDKs, and does not sell or share personal information with third parties.',
    ),
    _PolicySection(
      icon: Icons.delete_sweep_rounded,
      title: 'Deleting Your Data',
      body:
          'You control all stored information. Use "Reset all local data" inside Settings (or clear app storage in Android Settings) to permanently delete your saved readings, contacts, cached weather, and preferences.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.privacy_tip_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Privacy Policy',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyDeep, Color(0xFF0E4F88)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Privacy Comes First',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${AppConstants.appName} v${AppConstants.appVersion} is designed offline-first with minimal permissions and full user control.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 13.5,
                    height: 1.42,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Effective Date: December 2026',
                  style: TextStyle(
                    color: AppColors.skySoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(section.icon, color: AppColors.skyPrimary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              section.title,
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              section.body,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
