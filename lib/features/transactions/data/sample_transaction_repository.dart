import '../domain/entities/transaction.dart';
import '../domain/repositories/transaction_repository.dart';
import 'sample_transactions.dart';

/// Hands the screen the made-up list. Used by tests; the app reads the database.
class SampleTransactionRepository implements TransactionRepository {
  const SampleTransactionRepository();

  @override
  Future<List<Transaction>> loadAll() async => SampleTransactions.all;
}
