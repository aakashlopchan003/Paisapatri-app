import '../../../onboarding/data/consent_repository.dart';
import '../../../parsing/domain/entities/direction_result.dart';
import '../../../parsing/domain/parser/message_parser.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../domain/entities/captured_notification.dart';

enum CaptureOutcome { saved, duplicate, ignored }

/// Turns a money notification into a saved transaction.
/// Only the fields read from it are kept, never the text (DEC-2).
class CaptureSaver {
  CaptureSaver(this._transactions, this._consent);

  /// Payment apps tell us the bank by their package name (DEC-25).
  static const _appBanks = {
    'com.f1soft.esewa': 'eSewa',
    'com.khalti': 'Khalti',
    'com.f1soft.nabilmbank': 'Nabil Bank',
  };

  final TransactionRepository _transactions;
  final ConsentRepository _consent;

  Future<CaptureOutcome> save(CapturedNotification notification) async {
    if (!await _consent.hasConsent()) return CaptureOutcome.ignored;

    final result = parseMessage(
      notification.text,
      postTime: notification.postTime,
      sender: notification.sender,
    );
    final amount = result.amount;
    final direction = result.direction.direction;
    // Without both we cannot say what happened to the money. Adverts with a
    // price in them end up here too.
    if (!result.isTransaction || amount == null || direction == null) {
      return CaptureOutcome.ignored;
    }

    final bank = _appBanks[notification.app] ?? result.bank?.name;
    final transaction = Transaction(
      title: result.remark ?? bank ?? 'Payment',
      category: result.category,
      amount: direction == MoneyDirection.moneyOut ? -amount : amount,
      date: result.date ?? notification.postTime,
      bank: bank,
      accountMask: result.account,
      remark: result.remark,
      needsReview: result.needsReview,
      reviewReason: result.reviewReasons.isEmpty
          ? null
          : result.reviewReasons.join('; '),
    );

    if (await _transactions.hasMatch(transaction)) {
      return CaptureOutcome.duplicate;
    }
    await _transactions.save(transaction);
    return CaptureOutcome.saved;
  }
}
