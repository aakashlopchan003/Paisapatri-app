import 'package:flutter/services.dart';

import '../../domain/entities/captured_notification.dart';

/// Money notifications sent by the Android listener while the app is open.
class NotificationStream {
  const NotificationStream();

  static const channel = EventChannel('paisapatri/notifications');

  Stream<CapturedNotification> get notifications =>
      channel.receiveBroadcastStream().map((event) {
        final data = event as Map<Object?, Object?>;
        return CapturedNotification(
          app: data['app']! as String,
          title: data['title']! as String,
          text: data['text']! as String,
          postTime: DateTime.fromMillisecondsSinceEpoch(
            data['postTime']! as int,
          ),
          isSms: data['isSms']! as bool,
        );
      });
}
