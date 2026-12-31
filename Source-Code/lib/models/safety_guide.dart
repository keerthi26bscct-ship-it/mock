import 'package:material_ui/material_ui.dart';

import '../core/enums/storm_enums.dart';

class SafetyGuide {
  const SafetyGuide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.priorityLabel,
    required this.summary,
    required this.doList,
    required this.dontList,
  });

  final String id;
  final String title;
  final String subtitle;
  final SafetyCategory category;
  final IconData icon;
  final String priorityLabel;
  final String summary;
  final List<String> doList;
  final List<String> dontList;
}
