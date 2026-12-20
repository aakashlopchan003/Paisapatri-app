import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/parsing/domain/categoriser/categoriser.dart';
import 'package:paisa_patri/features/parsing/domain/entities/parsed_message.dart';
import 'package:paisa_patri/features/parsing/domain/parser/message_parser.dart';

import 'sample_messages.dart';

/// A made-up Nabil message with the given remark.
String withRemark(String remark, {String verb = 'debited'}) =>
    'Dear Customer, Your 080##11111 has been $verb by NPR 100.00 on '
    '05/10/2026 10:11:12, Remarks: $remark Download App: x';

void main() {
  test('reads a whole message', () {
    final result = parseMessage(narrOut);
    expect(result.isTransaction, isTrue);
    expect(result.amount, 1200.5);
    expect(result.date, DateTime(2026, 10, 13, 17, 20));
    expect(result.account, '000##000');
    expect(result.remark, 'BHATBHATENI S');
    expect(result.category, 'Groceries');
    expect(result.needsReview, isFalse);
  });

  test('picks the category from the service name', () {
    const expected = {
      'NTC topup 98XXXXXXXX': 'Mobile & Internet',
      'Electricity NEA bill': 'Utilities & Bills',
      'Khanepani': 'Utilities & Bills',
      'Domestic flight ticket': 'Travel & Tickets',
      'Toll payment': 'Transport',
      'Cable car': 'Entertainment & Leisure',
      'Life insurance premium': 'Insurance',
      'Policy loan repayment': 'Loan/EMI/Credit Card',
      'Credit card payment': 'Loan/EMI/Credit Card',
      'School fee': 'Education',
      'Mero Share IPO': 'Savings & Investment',
      'Govt revenue': 'Government & Taxes',
      'Traffic fine': 'Government & Taxes',
      'Hospital bill': 'Healthcare',
      'SMS charge': 'Bank Charges & Fees',
      'momo with friends': 'Food & Dining',
      'room rent': 'Rent/Housing',
      'Daraz order': 'Shopping',
      'restaur': 'Uncategorised', // a cut word is not guessed
    };
    for (final MapEntry(key: remark, value: category) in expected.entries) {
      expect(
        parseMessage(withRemark(remark)).category,
        category,
        reason: remark,
      );
    }
  });

  test('income words count only for money in', () {
    String credit(String remark) =>
        parseMessage(withRemark(remark, verb: 'deposited')).category;
    expect(credit('salary'), 'Salary');
    expect(credit('Dashain bonus'), 'Bonus');
    expect(credit('interest'), 'Interest');
    expect(credit('refund'), 'Refund/Reversal');
    expect(parseMessage(withRemark('salary')).category, 'Uncategorised');
  });

  test('wallet loads, cash and transfers', () {
    const expected = {
      nabilLoad: 'Wallet Load',
      laxmiLoad: 'Wallet Load',
      nmbEsewa: 'Wallet Load',
      esewaBank: 'Wallet Load',
      nabilAtm: 'Cash Withdrawal',
      laxmiReward: 'Reward/Cashback',
      nmbIbftIn: 'Transfer',
      fundTransfer: 'Transfer',
      ftIbft: 'Transfer',
      ftTopup: 'Mobile & Internet',
    };
    for (final MapEntry(key: text, value: category) in expected.entries) {
      expect(parseMessage(text).category, category, reason: text);
      expect(categories, contains(category));
    }
  });

  test('asks the user when unsure', () {
    for (final text in [esewaPerson, nabilIbftIn, narrIn, citizens]) {
      expect(parseMessage(text).needsReview, isTrue, reason: text);
    }
  });

  test('a notification with no date uses the time it arrived', () {
    final postTime = DateTime(2026, 10, 17, 8, 5);
    final result = parseMessage(esewaBank, postTime: postTime);
    expect(result.channel, MessageChannel.notification);
    expect(result.date, postTime);
    expect(result.dateSource, DateSource.postTime);

    expect(parseMessage(esewaBank).needsReview, isTrue);
  });

  test('ignores OTPs, balances and other messages', () {
    for (final text in [
      "G-123456 is your Google verification code. Don't share your code.",
      'Use OTP 123456 to confirm payment of NPR 500.00',
      'Your balance is NPR 9,000.00 as of today.',
      'Welcome to our new mobile banking app!',
    ]) {
      final result = parseMessage(text);
      expect(result.isTransaction, isFalse, reason: text);
      expect(result.needsReview, isFalse, reason: text);
    }
  });

  test('keeps a real transaction that mentions OTP', () {
    expect(parseMessage(withRemark('OTP recharge')).isTransaction, isTrue);
  });

  test('sends an amount with no direction to review', () {
    final result = parseMessage('A payment of NPR 300.00 was processed');
    expect(result.isTransaction, isTrue);
    expect(result.needsReview, isTrue);
  });
}
