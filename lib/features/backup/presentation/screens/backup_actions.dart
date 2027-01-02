import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../capture/presentation/providers/own_wallet_providers.dart';
import '../../../onboarding/presentation/providers/pay_day_providers.dart';
import '../../data/backup_codec.dart';
import '../providers/backup_providers.dart';
import 'backup_password_dialog.dart';

/// Asks for a password, then saves a locked copy where the user chooses.
Future<void> createBackup(BuildContext context, WidgetRef ref) async {
  final store = ref.read(backupStoreProvider);
  final codec = ref.read(backupCodecProvider);
  final files = ref.read(backupFilesProvider);
  final messenger = ScaffoldMessenger.of(context);

  final password = await _askPassword(context, isNew: true);
  if (password == null || !context.mounted) return;

  try {
    final bytes = await _whileWaiting(
      context,
      () async => codec.encode(await store.contents(), password),
    );
    final day = DateTime.now().toIso8601String().substring(0, 10);
    if (await files.save('paisapatri-$day.ppbackup', bytes)) {
      _say(messenger, 'Backup saved.');
    }
  } catch (_) {
    _say(messenger, 'The backup could not be saved.');
  }
}

/// Opens a backup file and adds what is missing to the phone.
Future<void> restoreBackup(BuildContext context, WidgetRef ref) async {
  final store = ref.read(backupStoreProvider);
  final codec = ref.read(backupCodecProvider);
  final files = ref.read(backupFilesProvider);
  final messenger = ScaffoldMessenger.of(context);

  try {
    final file = await files.pick();
    if (file == null || !context.mounted) return;
    final password = await _askPassword(context, isNew: false);
    if (password == null || !context.mounted) return;

    final added = await _whileWaiting(
      context,
      () async => store.restore(await codec.decode(file, password)),
    );
    if (context.mounted) {
      ref.invalidate(esewaNumberProvider);
      ref.invalidate(monthlyBudgetProvider);
    }
    _say(messenger, 'Backup restored. Payments added: $added.');
  } on BackupException catch (e) {
    _say(messenger, e.message);
  } catch (_) {
    _say(messenger, 'The file could not be opened.');
  }
}

Future<String?> _askPassword(BuildContext context, {required bool isNew}) =>
    showDialog<String>(
      context: context,
      builder: (_) => BackupPasswordDialog(isNew: isNew),
    );

/// Shows a spinner that cannot be dismissed while [work] runs.
Future<T> _whileWaiting<T>(
  BuildContext context,
  Future<T> Function() work,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    ),
  );
  try {
    return await work();
  } finally {
    navigator.pop();
  }
}

void _say(ScaffoldMessengerState messenger, String text) =>
    messenger.showSnackBar(SnackBar(content: Text(text)));
