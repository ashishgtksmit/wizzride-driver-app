import 'package:flutter/services.dart';

class NotificationHelper {
  static const platform = MethodChannel('custom_notification_channel');

  static Future<void> showOrderNotification(
      {required String title, required String body,}) async {
    try {
      await platform.invokeMethod('showCustomNotification', {
        'title': title,
        'body': body,
      });
    } on PlatformException catch (e) {
      print("Failed to show notification: ${e.message}");
    }
  }
}