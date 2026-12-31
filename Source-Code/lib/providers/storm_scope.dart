import 'package:material_ui/material_ui.dart';

import 'contacts_controller.dart';
import 'preparedness_controller.dart';
import 'storm_controller.dart';
import 'theme_controller.dart';

class StormScope extends InheritedWidget {
  const StormScope({
    super.key,
    required this.storm,
    required this.preparedness,
    required this.contacts,
    required this.theme,
    required super.child,
  });

  final StormController storm;
  final PreparednessController preparedness;
  final ContactsController contacts;
  final ThemeController theme;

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
        theme != oldWidget.theme;
  }
}
