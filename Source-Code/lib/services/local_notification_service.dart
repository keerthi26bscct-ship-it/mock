import 'package:flutter/services.dart';

/// Bridges to MainActivity's native Android NotificationManager channel.
/// Fails gracefully on non-Android platforms (such as Web preview or unit tests).
class LocalNotificationService {
  const LocalNotificationService();

  static const MethodChannel _channel = MethodChannel('com.example.stormsafe/notifications');

  Future<bool> requestPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestPermission');
      return granted ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return true;
    }
  }

  Future<bool> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      final shown = await _channel.invokeMethod<bool>('showNotification', {
        'id': id,
        'title': title,
        'body': body,
      });
      return shown ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> cancelAll() async {
    try {
      await _channel.invokeMethod<void>('cancelAll');
    } on PlatformException {
      // Ignore safely if unavailable.
    } on MissingPluginException {
      // Ignore safely on Web/tests.
    }
  }
}
