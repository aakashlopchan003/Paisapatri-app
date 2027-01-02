import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/storage_providers.dart';
import '../../data/pay_day_repository.dart';

final payDayRepositoryProvider = Provider<PayDayRepository>(
  (ref) => PayDayRepository(ref.watch(settingsStoreProvider)),
);

/// The saved monthly budget, or null.
final monthlyBudgetProvider = FutureProvider<double?>(
  (ref) => ref.watch(payDayRepositoryProvider).monthlyBudget(),
);
