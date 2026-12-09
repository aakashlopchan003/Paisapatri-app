import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/storage_providers.dart';
import '../../data/pin_repository.dart';

final pinRepositoryProvider = Provider<PinRepository>(
  (ref) => PinRepository(ref.watch(settingsStoreProvider)),
);
