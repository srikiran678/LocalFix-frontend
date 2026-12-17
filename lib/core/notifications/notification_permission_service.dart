import 'package:flutter/services.dart';

/// Bridges Android runtime notification permission (`POST_NOTIFICATIONS`),
/// OS notification settings, and local alert banners via MethodChannel.
class NotificationPermissionService {
  static const MethodChannel _channel =
      MethodChannel('com.example.localfix/permissions');

  Future<bool> isPermissionGranted() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'checkNotificationPermission',
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'requestNotificationPermission',
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openSystemNotificationSettings() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'openNotificationSettings',
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> showLocalNotification({
    required String title,
    required String body,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'showLocalNotification',
        {'title': title, 'body': body},
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
