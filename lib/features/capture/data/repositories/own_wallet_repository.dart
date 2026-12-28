import '../../../../core/storage/settings_store.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../domain/rules/esewa_load.dart';

/// The user's own eSewa number. It is stored on the phone only.
class OwnWalletRepository {
  OwnWalletRepository(this._store);

  static const _key = 'own_esewa_number';
  static final _mobile = RegExp(r'^9\d{9}$');

  final SettingsStore _store;

  /// A Nepali mobile number: 10 digits starting with 9.
  static bool isValid(String number) => _mobile.hasMatch(number);

  /// Null until the user has saved one.
  Future<String?> esewaNumber() => _store.read(_key);

  Future<void> saveEsewaNumber(String number) async {
    if (!isValid(number)) {
      throw ArgumentError('Not a 10-digit mobile number.');
    }
    await _store.write(_key, number);
  }

  /// Corrects the loads already saved. Returns how many changed.
  /// A category the user picked (not one of the two below) is left alone.
  Future<int> relabelLoads(TransactionRepository transactions) async {
    final own = await esewaNumber();
    var changed = 0;
    for (final t in await transactions.loadAll()) {
      if (t.amount >= 0) continue;
      if (t.category != 'Wallet Load' && t.category != 'Transfer') continue;
      final category = esewaLoadCategory(t.remark, own);
      if (category == null || category == t.category) continue;

      await transactions.save(
        Transaction(
          id: t.id,
          title: t.title,
          category: category,
          amount: t.amount,
          date: t.date,
          bank: t.bank,
          remark: t.remark,
          myNote: t.myNote,
          needsReview: t.needsReview,
          accountMask: t.accountMask,
          reviewReason: t.reviewReason,
        ),
      );
      changed++;
    }
    return changed;
  }
}
