import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../services/local_notification_service.dart';
import '../services/local_storage_service.dart';

class NotificationController extends ChangeNotifier {
  NotificationController({
    LocalStorageService? storage,
    LocalNotificationService service = const LocalNotificationService(),
  })  : _storage = storage,
        _service = service {
    _load();
  }

  final LocalStorageService? _storage;
  final LocalNotificationService _service;

  bool _enabled = false;
  bool _safetyReminders = true;
  bool _checklistReminders = true;
  int _reminderIntervalMinutes = 30;
  String? _statusMessage;

  bool get enabled => _enabled;
  bool get safetyReminders => _safetyReminders;
  bool get checklistReminders => _checklistReminders;
  int get reminderIntervalMinutes => _reminderIntervalMinutes;
  String? get statusMessage => _statusMessage;

  void _load() {
    final storage = _storage;
    if (storage == null) return;
    _enabled = storage.readBool(AppConstants.keyNotificationsEnabled) ?? false;
    _safetyReminders = storage.readBool(AppConstants.keySafetyRemindersEnabled) ?? true;
    _checklistReminders = storage.readBool(AppConstants.keyChecklistRemindersEnabled) ?? true;
    final savedInterval = storage.readInt(AppConstants.keyReminderIntervalMinutes);
    if (savedInterval == 15 || savedInterval == 30 || savedInterval == 60) {
      _reminderIntervalMinutes = savedInterval!;
    }
  }

  Future<bool> setEnabled(bool value) async {
    _statusMessage = null;
    if (value) {
      final granted = await _service.requestPermission();
      if (!granted) {
        _enabled = false;
        _statusMessage = 'Notification permission was denied. Enable it in Android Settings.';
        notifyListeners();
        await _storage?.writeBool(AppConstants.keyNotificationsEnabled, false);
        return false;
      }
      _enabled = true;
      _statusMessage = 'Local safety and checklist reminders are enabled.';
      notifyListeners();
      await _storage?.writeBool(AppConstants.keyNotificationsEnabled, true);
      return true;
    }

    _enabled = false;
    _statusMessage = 'Local notifications disabled.';
    await _service.cancelAll();
    notifyListeners();
    await _storage?.writeBool(AppConstants.keyNotificationsEnabled, false);
    return true;
  }

  Future<void> setSafetyReminders(bool value) async {
    _safetyReminders = value;
    notifyListeners();
    await _storage?.writeBool(AppConstants.keySafetyRemindersEnabled, value);
  }

  Future<void> setChecklistReminders(bool value) async {
    _checklistReminders = value;
    notifyListeners();
    await _storage?.writeBool(AppConstants.keyChecklistRemindersEnabled, value);
  }

  Future<void> setReminderIntervalMinutes(int minutes) async {
    if (minutes != 15 && minutes != 30 && minutes != 60) return;
    _reminderIntervalMinutes = minutes;
    notifyListeners();
    await _storage?.writeInt(AppConstants.keyReminderIntervalMinutes, minutes);
  }

  Future<bool> sendSafetyReminder({
    required String title,
    required String body,
    int id = 2001,
  }) async {
    if (!_enabled || !_safetyReminders) return false;
    return _service.showNotification(id: id, title: title, body: body);
  }

  Future<bool> sendChecklistReminder({
    required int remainingPreStorm,
    required int remainingKit,
  }) async {
    if (!_enabled || !_checklistReminders) return false;

    final body = (remainingPreStorm == 0 && remainingKit == 0)
        ? 'Great job! Your Pre-Storm checklist and Emergency Kit are 100% ready.'
        : 'Pending tasks: $remainingPreStorm pre-storm items and $remainingKit emergency kit supplies. Review your checklist now.';

    return _service.showNotification(
      id: 2002,
      title: 'StormSafe Checklist Reminder',
      body: body,
    );
  }

  Future<bool> sendTestReminder() async {
    if (!_enabled) return false;
    return _service.showNotification(
      id: 2099,
      title: 'StormSafe Test Reminder',
      body: 'Local notifications are active! You will receive safety & checklist reminders here.',
    );
  }
}
