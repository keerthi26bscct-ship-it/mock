import 'package:material_ui/material_ui.dart';

import '../models/safety_guide.dart';
import '../screens/after_storm_screen.dart';
import '../screens/awareness_screen.dart';
import '../screens/dos_and_donts_screen.dart';
import '../screens/emergency_kit_screen.dart';
import '../screens/guide_detail_screen.dart';
import '../screens/indoor_safety_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/outdoor_safety_screen.dart';
import '../screens/privacy_policy_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/travel_safety_screen.dart';
import '../screens/weather_alerts_screen.dart';

abstract final class AppRoutes {
  static const String settings = '/settings';
  static const String guideDetail = '/guide-detail';
  static const String onboarding = '/onboarding';
  static const String awareness = '/awareness';
  static const String dosAndDonts = '/dos-and-donts';
  static const String indoorSafety = '/indoor-safety';
  static const String outdoorSafety = '/outdoor-safety';
  static const String travelSafety = '/travel-safety';
  static const String emergencyKit = '/emergency-kit';
  static const String weatherAlerts = '/weather-alerts';
  static const String afterStorm = '/after-storm';
  static const String privacyPolicy = '/privacy-policy';

  static Future<void> openSettings(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: settings),
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  static Future<void> openGuideDetail(BuildContext context, SafetyGuide guide) {
    if (guide.id == 'indoors-core') {
      return openIndoorSafety(context);
    }
    if (guide.id == 'outdoors-caught') {
      return openOutdoorSafety(context);
    }
    if (guide.id == 'vehicle-safety') {
      return openTravelSafety(context);
    }
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: guideDetail),
        builder: (_) => GuideDetailScreen(guide: guide),
      ),
    );
  }

  static Future<void> openOutdoorSafety(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: outdoorSafety),
        builder: (_) => const OutdoorSafetyScreen(),
      ),
    );
  }

  static Future<void> openTravelSafety(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: travelSafety),
        builder: (_) => const TravelSafetyScreen(),
      ),
    );
  }

  static Future<void> openEmergencyKit(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: emergencyKit),
        builder: (_) => const EmergencyKitScreen(),
      ),
    );
  }

  static Future<void> openWeatherAlerts(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: weatherAlerts),
        builder: (_) => const WeatherAlertsScreen(),
      ),
    );
  }

  static Future<void> openAfterStorm(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: afterStorm),
        builder: (_) => const AfterStormScreen(),
      ),
    );
  }

  static Future<void> openPrivacyPolicy(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: privacyPolicy),
        builder: (_) => const PrivacyPolicyScreen(),
      ),
    );
  }

  static Future<void> openIndoorSafety(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: indoorSafety),
        builder: (_) => const IndoorSafetyScreen(),
      ),
    );
  }

  static Future<void> openOnboardingReplay(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: onboarding),
        builder: (_) => const OnboardingScreen(
          nextScreen: SizedBox.shrink(),
          isReplay: true,
        ),
      ),
    );
  }

  static Future<void> openAwareness(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: awareness),
        builder: (_) => const AwarenessScreen(),
      ),
    );
  }

  static Future<void> openDosAndDonts(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: dosAndDonts),
        builder: (_) => const DosAndDontsScreen(),
      ),
    );
  }
}
