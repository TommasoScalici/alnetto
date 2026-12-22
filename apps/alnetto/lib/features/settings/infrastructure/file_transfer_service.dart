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

/// Exception thrown when a user-picked file exceeds the allowed import byte budget.
final class PickedFileTooLargeException implements Exception {
  /// Creates a [PickedFileTooLargeException].
  const PickedFileTooLargeException({required this.actualBytes, required this.maxBytes});

  /// Reported file size in bytes.
  final int actualBytes;

  /// Maximum permitted size in bytes.
  final int maxBytes;

  @override
  String toString() =>
      'PickedFileTooLargeException(actualBytes: $actualBytes, maxBytes: $maxBytes)';
}

/// Abstract platform adapter for sharing exported files and picking import files.
abstract interface class FileTransferService {
  /// Default maximum picked import file size (10 MB) matching `DataExportImportService`.
  static const int defaultMaxPickBytes = 10 * 1024 * 1024;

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
    int? maxBytes = defaultMaxPickBytes,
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
    await SharePlus.instance.share(
      ShareParams(files: [xFile], fileNameOverrides: [fileName], subject: subject ?? fileName),
    );
  }

  @override
  Future<PickedTransferFile?> pickFile({
    List<String> allowedExtensions = const ['json', 'csv', 'xlsx'],
    int? maxBytes = FileTransferService.defaultMaxPickBytes,
  }) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );

    if (file == null) return null;
    if (maxBytes != null) {
      final reportedSize = file.lengthSync() ?? await file.length() ?? await file.xFile.length();
      if (reportedSize > maxBytes) {
        throw PickedFileTooLargeException(actualBytes: reportedSize, maxBytes: maxBytes);
      }
    }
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
    int? maxBytes = FileTransferService.defaultMaxPickBytes,
  }) async {
    if (queuedPickFiles.isEmpty) return null;
    final next = queuedPickFiles.removeAt(0);
    if (maxBytes != null && next.bytes.length > maxBytes) {
      throw PickedFileTooLargeException(actualBytes: next.bytes.length, maxBytes: maxBytes);
    }
    return next;
  }
}
