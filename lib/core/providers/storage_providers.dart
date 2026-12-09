import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/settings_store.dart';

/// The settings store used by the whole app.
/// `main.dart` replaces this with the real database; tests replace it with
/// an in-memory store.
final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError('settingsStoreProvider is set in main.'),
);
