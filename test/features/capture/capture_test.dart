import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/capture/data/datasources/capture_log.dart';
import 'package:paisa_patri/features/capture/data/datasources/notification_stream.dart';
import 'package:paisa_patri/features/capture/domain/entities/captured_notification.dart';

// A made-up message.
const _text =
    'Dear Customer, Your 080##11111 has been withdrawn by NPR 250.00 on '
    '05/10/2026 10:11:12, Remarks: eSewa Load 1234567';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads what Android sends', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          NotificationStream.channel,
          MockStreamHandler.inline(
            onListen: (arguments, events) => events.success({
              'app': 'com.google.android.apps.messaging',
              'title': 'TEST_BANK',
              'text': _text,
              'postTime': DateTime(2026, 10, 5).millisecondsSinceEpoch,
              'isSms': true,
            }),
          ),
        );

    final result = await const NotificationStream().notifications.first;

    expect(result.sender, 'TEST_BANK');
    expect(result.text, _text);
    expect(result.postTime, DateTime(2026, 10, 5));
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
