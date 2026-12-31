import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../services/local_storage_service.dart';

class ThemeController extends ChangeNotifier {
  ThemeController({LocalStorageService? storage}) : _storage = storage {
    _load();
  }

  final LocalStorageService? _storage;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void _load() {
    final saved = _storage?.readString(AppConstants.keyThemeMode);
    if (saved == null) return;
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage?.writeString(AppConstants.keyThemeMode, mode.name);
  }
}
