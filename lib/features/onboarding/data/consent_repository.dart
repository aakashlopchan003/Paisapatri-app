import '../../../core/storage/settings_store.dart';

/// Remembers whether the user agreed on the Welcome screen, and when (F-54).
class ConsentRepository {
  ConsentRepository(this._store);

  static const _key = 'consent_given_at';

  final SettingsStore _store;

  Future<bool> hasConsent() async => await _store.read(_key) != null;

  /// When the user agreed, or null if they have not.
  Future<DateTime?> consentTime() async {
    final saved = await _store.read(_key);
    return saved == null ? null : DateTime.parse(saved);
  }

  Future<void> saveConsent(DateTime when) =>
      _store.write(_key, when.toIso8601String());
}
