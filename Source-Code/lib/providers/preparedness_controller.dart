import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/storm_safety_data.dart';
import '../core/enums/storm_enums.dart';
import '../models/checklist_item.dart';
import '../services/local_storage_service.dart';

class PreparednessController extends ChangeNotifier {
  PreparednessController({LocalStorageService? storage}) : _storage = storage {
    _load();
  }

  final LocalStorageService? _storage;
  List<ChecklistItem> _items = List<ChecklistItem>.from(StormSafetyData.defaultChecklist);
  ChecklistCategory _selectedCategory = ChecklistCategory.all;

  List<ChecklistItem> get allItems => List.unmodifiable(_items);
  ChecklistCategory get selectedCategory => _selectedCategory;

  List<ChecklistItem> get filteredItems {
    if (_selectedCategory == ChecklistCategory.all) {
      return List.unmodifiable(_items);
    }
    return List.unmodifiable(
      _items.where((item) => item.category == _selectedCategory),
    );
  }

  int get completedCount => _items.where((item) => item.isCompleted).length;
  int get totalCount => _items.length;

  int get preStormCompletedCount => _items
      .where((item) => item.category == ChecklistCategory.homePrep && item.isCompleted)
      .length;
  int get preStormTotalCount =>
      _items.where((item) => item.category == ChecklistCategory.homePrep).length;
  bool get isPreStormComplete =>
      preStormTotalCount > 0 && preStormCompletedCount == preStormTotalCount;

  List<ChecklistItem> get emergencyKitItems => List.unmodifiable(
        _items.where((item) => item.category == ChecklistCategory.emergencyKit),
      );
  int get kitCompletedCount => emergencyKitItems.where((item) => item.isCompleted).length;
  int get kitTotalCount => emergencyKitItems.length;
  double get kitProgress => kitTotalCount == 0 ? 0.0 : kitCompletedCount / kitTotalCount;
  int get kitReadinessPercent => (kitProgress * 100).round();

  double get readinessProgress => totalCount == 0 ? 0.0 : completedCount / totalCount;

  int get readinessPercent => (readinessProgress * 100).round();

  void _load() {
    final saved = _storage?.readJsonList(AppConstants.keyChecklist);
    if (saved == null || saved.isEmpty) {
      _items = List<ChecklistItem>.from(StormSafetyData.defaultChecklist);
      return;
    }
    _items = saved.map(ChecklistItem.fromJson).toList();
  }

  void setCategory(ChecklistCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> toggleItem(String id) async {
    _items = _items
        .map((item) => item.id == id ? item.copyWith(isCompleted: !item.isCompleted) : item)
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> addCustomItem({
    required String title,
    String subtitle = '',
    required ChecklistCategory category,
  }) async {
    final targetCategory =
        category == ChecklistCategory.all ? ChecklistCategory.emergencyKit : category;
    final newItem = ChecklistItem(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty ? 'Custom preparedness item' : subtitle.trim(),
      category: targetCategory,
      isCustom: true,
    );
    _items = [newItem, ..._items];
    notifyListeners();
    await _persist();
  }

  Future<void> deleteItem(String id) async {
    _items = _items.where((item) => item.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> resetChecks() async {
    _items = _items.map((item) => item.copyWith(isCompleted: false)).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> resetCategoryChecks(ChecklistCategory category) async {
    _items = _items
        .map(
          (item) => item.category == category
              ? item.copyWith(isCompleted: false)
              : item,
        )
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> restoreDefaults() async {
    _items = List<ChecklistItem>.from(StormSafetyData.defaultChecklist);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    await _storage?.writeJsonList(
      AppConstants.keyChecklist,
      _items.map((item) => item.toJson()).toList(),
    );
  }
}
