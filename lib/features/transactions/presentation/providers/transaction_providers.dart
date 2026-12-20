import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/transaction_repository.dart';

/// Where the app's transactions come from.
/// `main.dart` replaces this with the database; tests replace it with the
/// sample list.
final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) =>
      throw UnimplementedError('transactionRepositoryProvider is set in main.'),
);
