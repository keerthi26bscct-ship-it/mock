import 'package:material_ui/material_ui.dart';

import '../services/local_storage_service.dart';
import 'contacts_controller.dart';
import 'notification_controller.dart';
import 'preferences_controller.dart';
import 'preparedness_controller.dart';
import 'storm_controller.dart';
import 'theme_controller.dart';
import 'weather_controller.dart';

class StormScope extends InheritedWidget {
  const StormScope({
    super.key,
    required this.storm,
    required this.preparedness,
    required this.contacts,
    required this.theme,
    required this.weather,
    required this.notifications,
    required this.preferences,
    this.storage,
    required super.child,
  });

  final StormController storm;
  final PreparednessController preparedness;
  final ContactsController contacts;
  final ThemeController theme;
  final WeatherController weather;
  final NotificationController notifications;
  final PreferencesController preferences;
  final LocalStorageService? storage;

  static StormScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StormScope>();
    assert(scope != null, 'No StormScope found in widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(StormScope oldWidget) {
    return storm != oldWidget.storm ||
        preparedness != oldWidget.preparedness ||
        contacts != oldWidget.contacts ||
        theme != oldWidget.theme ||
        weather != oldWidget.weather ||
        notifications != oldWidget.notifications ||
        preferences != oldWidget.preferences;
  }
}
