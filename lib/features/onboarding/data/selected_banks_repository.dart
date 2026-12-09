import '../../../core/storage/settings_store.dart';

/// Remembers which banks and wallets the user chose to watch.
/// Only the short ids (see `supported_banks.dart`) are saved.
class SelectedBanksRepository {
  SelectedBanksRepository(this._store);

  static const _key = 'selected_bank_ids';

  final SettingsStore _store;

  /// The saved ids, or an empty list if the user has not chosen yet.
  Future<List<String>> loadSelected() async {
    final saved = await _store.read(_key);
    if (saved == null || saved.isEmpty) return [];
    return saved.split(',');
  }

  /// Saves [ids], replacing any earlier choice. An empty list is allowed.
  Future<void> saveSelected(List<String> ids) =>
      _store.write(_key, ids.join(','));

  /// True once the user has passed the Choose banks screen,
  /// even if they picked nothing.
  Future<bool> hasChosen() async => await _store.read(_key) != null;
}
