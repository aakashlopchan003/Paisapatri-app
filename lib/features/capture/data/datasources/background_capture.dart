import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/captured_notification.dart';
import '../repositories/capture_saver.dart';
import 'capture_log.dart';

const backgroundCaptureChannel = MethodChannel('paisapatri/capture_background');

/// Saves each notification Android sends, then tells Android it is ready.
Future<void> startBackgroundCapture(CaptureSaver saver) async {
  // One at a time, so a repeat cannot slip past the duplicate check.
  var queue = Future<void>.value();

  backgroundCaptureChannel.setMethodCallHandler((call) {
    final reply = queue.then((_) async {
      final notification = CapturedNotification.fromMap(
        call.arguments as Map<Object?, Object?>,
      );
      final outcome = await saver.save(notification);
      if (kDebugMode) {
        debugPrint(describeCapture(notification, outcome.name));
      }
      return outcome.name;
    });
    // A failure must not stop the notifications after it.
    queue = reply.then<void>((_) {}, onError: (_) {});
    return reply;
  });

  await backgroundCaptureChannel.invokeMethod<void>('ready');
}
