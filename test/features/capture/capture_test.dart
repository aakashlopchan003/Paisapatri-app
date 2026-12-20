import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/capture/data/datasources/capture_log.dart';
import 'package:paisa_patri/features/capture/data/datasources/background_capture.dart';
import 'package:paisa_patri/features/capture/data/repositories/capture_saver.dart';
import 'package:paisa_patri/features/capture/domain/entities/captured_notification.dart';

// A made-up message.
const _text =
    'Dear Customer, Your 080##11111 has been withdrawn by NPR 250.00 on '
    '05/10/2026 10:11:12, Remarks: eSewa Load 1234567';

class _FakeSaver implements CaptureSaver {
  final received = <CapturedNotification>[];

  @override
  Future<CaptureOutcome> save(CapturedNotification notification) async {
    received.add(notification);
    return CaptureOutcome.saved;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads what Android sends', () {
    final result = CapturedNotification.fromMap({
      'app': 'com.google.android.apps.messaging',
      'title': 'TEST_BANK',
      'text': _text,
      'postTime': DateTime(2026, 10, 5).millisecondsSinceEpoch,
      'isSms': true,
    });

    expect(result.sender, 'TEST_BANK');
    expect(result.text, _text);
    expect(result.postTime, DateTime(2026, 10, 5));
  });

  test('says it is ready, then saves what it is sent', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(backgroundCaptureChannel, (call) async {
      calls.add(call.method);
      return null;
    });
    final saver = _FakeSaver();

    await startBackgroundCapture(saver);
    expect(calls, ['ready']);

    ByteData? reply;
    await messenger.handlePlatformMessage(
      backgroundCaptureChannel.name,
      backgroundCaptureChannel.codec.encodeMethodCall(
        MethodCall('notification', {
          'app': 'com.f1soft.esewa',
          'title': 'eSewa',
          'text': _text,
          'postTime': 0,
          'isSms': false,
        }),
      ),
      (data) => reply = data,
    );
    await pumpEventQueue();

    expect(saver.received.single.app, 'com.f1soft.esewa');
    expect(backgroundCaptureChannel.codec.decodeEnvelope(reply!), 'saved');
  });

  test('the log line never contains the message', () {
    final line = describeCapture(
      CapturedNotification(
        app: 'com.google.android.apps.messaging',
        title: 'TEST_BANK',
        text: _text,
        postTime: DateTime(2026, 10, 5),
        isSms: true,
      ),
    );

    expect(line, contains('amount=250.0'));
    expect(line, contains('category=Wallet Load'));
    expect(line, isNot(contains('080##11111')));
    expect(line, isNot(contains('Remarks')));
  });
}
