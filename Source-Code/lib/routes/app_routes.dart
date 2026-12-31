import 'package:material_ui/material_ui.dart';

import '../models/safety_guide.dart';
import '../screens/guide_detail_screen.dart';
import '../screens/settings_screen.dart';

abstract final class AppRoutes {
  static const String settings = '/settings';
  static const String guideDetail = '/guide-detail';

  static Future<void> openSettings(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: settings),
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  static Future<void> openGuideDetail(BuildContext context, SafetyGuide guide) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: guideDetail),
        builder: (_) => GuideDetailScreen(guide: guide),
      ),
    );
  }
}
