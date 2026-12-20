import 'package:flutter/services.dart';

/// Talks to the Android side about notification access.
class NotificationAccess {
  const NotificationAccess();

  static const channel = MethodChannel('paisapatri/capture');

  /// Opens the phone's Notification Access screen.
  /// Returns false if it could not be opened.
  Future<bool> openSettings() async {
    try {
      await channel.invokeMethod<void>('openAccessSettings');
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false; // Not running on Android.
    }
  }
}
