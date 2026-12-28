import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/backup_codec.dart';
import '../../data/backup_files.dart';
import '../../data/backup_store.dart';

/// `main.dart` replaces this with one that uses the database.
final backupStoreProvider = Provider<BackupStore>(
  (ref) => throw UnimplementedError('backupStoreProvider is set in main.'),
);

final backupCodecProvider = Provider<BackupCodec>((ref) => const BackupCodec());

final backupFilesProvider = Provider<BackupFiles>((ref) => const BackupFiles());
