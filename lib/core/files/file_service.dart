import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Saving and opening user files through the platform's dialogs.
abstract interface class FileService {
  /// Asks where to save [bytes]. Returns `false` if the user cancelled.
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  });

  /// Lets the user pick one file with one of [extensions]. Returns its
  /// bytes, or `null` if the user cancelled.
  Future<Uint8List?> open({required List<String> extensions});
}

/// [FileService] backed by `file_picker`: native dialogs on mobile and
/// desktop, a download and an upload on the web.
final class PlatformFileService implements FileService {
  const PlatformFileService();

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async =>
      await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: mimeType,
      ) !=
      null;

  @override
  Future<Uint8List?> open({required List<String> extensions}) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    return file?.readAsBytes();
  }
}
