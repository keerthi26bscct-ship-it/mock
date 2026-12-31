import '../core/enums/storm_enums.dart';

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    this.isCompleted = false,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final ChecklistCategory category;
  final bool isCompleted;
  final bool isCustom;

  ChecklistItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    ChecklistCategory? category,
    bool? isCompleted,
    bool? isCustom,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'category': category.name,
        'isCompleted': isCompleted,
        'isCustom': isCustom,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? ChecklistCategory.emergencyKit.name;
    final category = ChecklistCategory.values.firstWhere(
      (item) => item.name == categoryName,
      orElse: () => ChecklistCategory.emergencyKit,
    );

    return ChecklistItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      category: category,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }
}
