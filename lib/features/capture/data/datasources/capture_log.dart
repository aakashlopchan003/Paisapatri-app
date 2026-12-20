import '../../../parsing/domain/parser/message_parser.dart';
import '../../domain/entities/captured_notification.dart';

/// A line describing what was read, for checking capture on a real phone.
/// The message text is left out on purpose.
String describeCapture(CapturedNotification notification, [String? outcome]) {
  final result = parseMessage(
    notification.text,
    postTime: notification.postTime,
    sender: notification.sender,
  );
  return 'capture: app=${notification.app} '
      'sender=${notification.sender ?? '-'} '
      'transaction=${result.isTransaction} '
      'amount=${result.amount} '
      'type=${result.direction.type?.name} '
      'bank=${result.bank?.name} '
      'category=${result.category}'
      '${outcome == null ? '' : ' result=$outcome'}';
}
