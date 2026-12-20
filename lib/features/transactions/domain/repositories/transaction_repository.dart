import '../entities/transaction.dart';

/// How a screen asks for transactions. The screen does not read storage itself.
abstract class TransactionRepository {
  Future<List<Transaction>> loadAll();

  /// Adds a new transaction, or changes the saved one with the same id.
  /// Returns the id.
  Future<String> save(Transaction transaction);

  /// True if this payment is already saved, even if it was deleted since.
  Future<bool> hasMatch(Transaction transaction);

  /// Fires after a transaction is saved or deleted.
  Stream<void> get changes;
}
