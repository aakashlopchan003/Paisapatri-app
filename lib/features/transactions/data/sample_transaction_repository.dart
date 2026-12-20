import '../domain/entities/transaction.dart';
import '../domain/repositories/transaction_repository.dart';
import 'sample_transactions.dart';

/// Hands the screen the made-up list. Used by tests; the app reads the database.
class SampleTransactionRepository implements TransactionRepository {
  const SampleTransactionRepository();

  @override
  Future<List<Transaction>> loadAll() async => SampleTransactions.all;

  @override
  Future<String> save(Transaction transaction) =>
      throw UnsupportedError('The sample list cannot be changed.');

  @override
  Future<bool> hasMatch(Transaction transaction) async => false;

  @override
  Stream<void> get changes => const Stream.empty();
}
