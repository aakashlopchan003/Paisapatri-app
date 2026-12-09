import 'package:paisa_patri/core/storage/settings_store.dart';

/// A [SettingsStore] kept in a map, so tests need no real database.
class InMemorySettingsStore implements SettingsStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
