/// One money notification, held in memory only until it is parsed.
/// [text] must never be saved or printed (DEC-2).
class CapturedNotification {
  const CapturedNotification({
    required this.app,
    required this.title,
    required this.text,
    required this.postTime,
    required this.isSms,
  });

  /// The Android package name of the app that showed it.
  final String app;
  final String title;
  final String text;
  final DateTime postTime;
  final bool isSms;

  /// The SMS sender name or ID. Other apps have none.
  String? get sender => isSms ? title : null;
}
