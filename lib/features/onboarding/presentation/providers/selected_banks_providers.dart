import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/storage_providers.dart';
import '../../data/selected_banks_repository.dart';

final selectedBanksRepositoryProvider = Provider<SelectedBanksRepository>(
  (ref) => SelectedBanksRepository(ref.watch(settingsStoreProvider)),
);
