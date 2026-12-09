import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/storage_providers.dart';
import '../../data/consent_repository.dart';

final consentRepositoryProvider = Provider<ConsentRepository>(
  (ref) => ConsentRepository(ref.watch(settingsStoreProvider)),
);
