import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// The phone's own screens for saving and opening a file.
class BackupFiles {
  const BackupFiles();

  /// False if the user backed out.
  Future<bool> save(String name, Uint8List bytes) async =>
      await FilePicker.saveFile(fileName: name, bytes: bytes) != null;

  /// Null if the user backed out.
  Future<Uint8List?> pick() async =>
      (await FilePicker.pickFile())?.readAsBytes();
}
