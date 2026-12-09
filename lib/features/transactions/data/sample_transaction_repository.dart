import '../domain/entities/transaction.dart';
import '../domain/repositories/transaction_repository.dart';
import 'sample_transactions.dart';

/// Hands the screen the made-up list. A database will replace this later.
class SampleTransactionRepository implements TransactionRepository {
  const SampleTransactionRepository();

  @override
  List<Transaction> loadAll() => SampleTransactions.all;
}
