import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/attachment_model.dart';

/// Handles picking, copying locally, opening, and deleting PDF/image attachments.
class AttachmentService {
  AttachmentService._();
  static final AttachmentService instance = AttachmentService._();

  final ImagePicker _imagePicker = ImagePicker();

  Future<Directory> _attachmentsDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDir.path, 'mizan_attachments'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Picks one or more PDF files from device storage and saves local copies.
  Future<List<AttachmentModel>> pickPdfFiles({
    required String ownerType,
    required int ownerId,
  }) async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (picked.isEmpty) return const [];

    final dir = await _attachmentsDir();
    final results = <AttachmentModel>[];
    for (final file in picked) {
      final bytes = await file.readAsBytes();
      final safeName = _uniqueFileName(file.name, fallbackExt: 'pdf');
      final destPath = p.join(dir.path, safeName);
      final localFile = File(destPath);
      await localFile.writeAsBytes(bytes, flush: true);

      results.add(
        AttachmentModel(
          ownerType: ownerType,
          ownerId: ownerId,
          fileName: file.name,
          filePath: destPath,
          fileType: 'pdf',
          sizeBytes: bytes.length,
          createdAt: DateTime.now(),
        ),
      );
    }
    return results;
  }

  /// Picks an image from the gallery or camera and saves a local copy.
  Future<AttachmentModel?> pickImage({
    required String ownerType,
    required int ownerId,
    required ImageSource source,
  }) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 88,
    );
    if (picked == null) return null;

    final dir = await _attachmentsDir();
    final bytes = await picked.readAsBytes();
    final ext = p.extension(picked.name).replaceFirst('.', '');
    final safeName = _uniqueFileName(
      picked.name,
      fallbackExt: ext.isEmpty ? 'jpg' : ext,
    );
    final destPath = p.join(dir.path, safeName);
    final localFile = File(destPath);
    await localFile.writeAsBytes(bytes, flush: true);

    return AttachmentModel(
      ownerType: ownerType,
      ownerId: ownerId,
      fileName: picked.name,
      filePath: destPath,
      fileType: 'image',
      sizeBytes: bytes.length,
      createdAt: DateTime.now(),
    );
  }

  /// Opens a stored attachment using the platform's default viewer.
  Future<OpenResult> openAttachment(AttachmentModel attachment) {
    return OpenFilex.open(attachment.filePath);
  }

  /// Deletes the local file from disk if it exists.
  Future<void> deleteLocalFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore cleanup errors for already-removed files.
    }
  }

  String _uniqueFileName(String originalName, {required String fallbackExt}) {
    final base = p.basenameWithoutExtension(originalName).replaceAll(
          RegExp(r'[^\w\u0600-\u06FF-]+'),
          '_',
        );
    final ext = p.extension(originalName).isNotEmpty
        ? p.extension(originalName)
        : '.$fallbackExt';
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return '${base}_$stamp$ext';
  }
}
