/// Reads and writes small named values, such as the consent time.
/// Repositories use this instead of talking to the database directly.
abstract class SettingsStore {
  /// The saved value, or null if nothing is saved under [key].
  Future<String?> read(String key);

  /// Saves [value] under [key], replacing any old value.
  Future<void> write(String key, String value);
}
