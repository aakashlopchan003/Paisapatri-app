import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/notification_access.dart';

/// Tests replace this so no real settings screen is needed.
final notificationAccessProvider = Provider<NotificationAccess>(
  (ref) => const NotificationAccess(),
);
