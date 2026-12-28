import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/storage_providers.dart';
import '../../data/repositories/own_wallet_repository.dart';

final ownWalletRepositoryProvider = Provider<OwnWalletRepository>(
  (ref) => OwnWalletRepository(ref.watch(settingsStoreProvider)),
);

/// The saved eSewa number, or null.
final esewaNumberProvider = FutureProvider<String?>(
  (ref) => ref.watch(ownWalletRepositoryProvider).esewaNumber(),
);
