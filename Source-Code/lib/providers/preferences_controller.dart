import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../services/local_storage_service.dart';

enum AppLanguage {
  english('en', 'English', 'EN'),
  tamil('ta', 'தமிழ் (Tamil)', 'TA'),
  hindi('hi', 'हिन्दी (Hindi)', 'HI'),
  spanish('es', 'Español', 'ES');

  const AppLanguage(this.code, this.label, this.shortCode);

  final String code;
  final String label;
  final String shortCode;
}

/// Persists user language and accessibility preferences locally on device.
class PreferencesController extends ChangeNotifier {
  PreferencesController({LocalStorageService? storage}) : _storage = storage {
    _load();
  }

  final LocalStorageService? _storage;

  AppLanguage _language = AppLanguage.english;
  bool _largeText = false;
  bool _highContrast = false;
  bool _reduceMotion = false;

  AppLanguage get language => _language;
  bool get largeText => _largeText;
  bool get highContrast => _highContrast;
  bool get reduceMotion => _reduceMotion;

  double get textScaleFactor => _largeText ? 1.18 : 1.0;

  void _load() {
    final storage = _storage;
    if (storage == null) return;

    final savedLang = storage.readString(AppConstants.keyAppLanguage);
    if (savedLang != null) {
      _language = AppLanguage.values.firstWhere(
        (lang) => lang.code == savedLang,
        orElse: () => AppLanguage.english,
      );
    }

    _largeText = storage.readBool(AppConstants.keyLargeText) ?? false;
    _highContrast = storage.readBool(AppConstants.keyHighContrast) ?? false;
    _reduceMotion = storage.readBool(AppConstants.keyReduceMotion) ?? false;
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
    await _storage?.writeString(AppConstants.keyAppLanguage, lang.code);
  }

  Future<void> setLargeText(bool value) async {
    if (_largeText == value) return;
    _largeText = value;
    notifyListeners();
    await _storage?.writeBool(AppConstants.keyLargeText, value);
  }

  Future<void> setHighContrast(bool value) async {
    if (_highContrast == value) return;
    _highContrast = value;
    notifyListeners();
    await _storage?.writeBool(AppConstants.keyHighContrast, value);
  }

  Future<void> setReduceMotion(bool value) async {
    if (_reduceMotion == value) return;
    _reduceMotion = value;
    notifyListeners();
    await _storage?.writeBool(AppConstants.keyReduceMotion, value);
  }

  Future<void> resetPreferences() async {
    _language = AppLanguage.english;
    _largeText = false;
    _highContrast = false;
    _reduceMotion = false;
    notifyListeners();
    await _storage?.writeString(AppConstants.keyAppLanguage, AppLanguage.english.code);
    await _storage?.writeBool(AppConstants.keyLargeText, false);
    await _storage?.writeBool(AppConstants.keyHighContrast, false);
    await _storage?.writeBool(AppConstants.keyReduceMotion, false);
  }
}
