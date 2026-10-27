import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

/// Represents a picked file payload from device storage.
@immutable
final class PickedTransferFile {
  /// Creates a [PickedTransferFile].
  const PickedTransferFile({required this.name, required this.bytes});

  /// The file name including extension.
  final String name;

  /// Binary file contents.
  final List<int> bytes;

  /// Decodes binary bytes as UTF-8 text with fallback.
  String get text => utf8.decode(bytes, allowMalformed: true);
}

/// Abstract platform adapter for sharing exported files and picking import files.
abstract interface class FileTransferService {
  /// Shares an exported file with native Android Share Sheet or apps.
  Future<void> shareFile({
    required String fileName,
    required List<int> bytes,
    required String mimeType,
    String? subject,
  });

  /// Prompts the system file picker to select an import file (.json, .csv, .xlsx).
  Future<PickedTransferFile?> pickFile({
    List<String> allowedExtensions = const ['json', 'csv', 'xlsx'],
  });
}

/// Production implementation using `share_plus` and `file_picker`.
final class NativeFileTransferService implements FileTransferService {
  /// Creates a [NativeFileTransferService].
  const NativeFileTransferService();

  @override
  Future<void> shareFile({
    required String fileName,
    required List<int> bytes,
    required String mimeType,
    String? subject,
  }) async {
    final xFile = XFile.fromData(Uint8List.fromList(bytes), name: fileName, mimeType: mimeType);
    await SharePlus.instance.share(ShareParams(files: [xFile], subject: subject ?? fileName));
  }

  @override
  Future<PickedTransferFile?> pickFile({
    List<String> allowedExtensions = const ['json', 'csv', 'xlsx'],
  }) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );

    if (file == null) return null;
    final bytes = await file.xFile.readAsBytes();

    return PickedTransferFile(name: file.name, bytes: bytes);
  }
}

/// In-memory fake implementation for headless testing and widget previews.
final class FakeFileTransferService implements FileTransferService {
  /// Queue of files returned on subsequent [pickFile] calls.
  final List<PickedTransferFile> queuedPickFiles = [];

  /// History of all shared files.
  final List<({String fileName, List<int> bytes, String mimeType})> sharedFiles = [];

  @override
  Future<void> shareFile({
    required String fileName,
    required List<int> bytes,
    required String mimeType,
    String? subject,
  }) async {
    sharedFiles.add((fileName: fileName, bytes: bytes, mimeType: mimeType));
  }

  @override
  Future<PickedTransferFile?> pickFile({
    List<String> allowedExtensions = const ['json', 'csv', 'xlsx'],
  }) async {
    if (queuedPickFiles.isEmpty) return null;
    return queuedPickFiles.removeAt(0);
  }
}
