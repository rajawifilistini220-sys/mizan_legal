import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../database/database_helper.dart';

/// Exports and imports 100% local JSON backups of the entire SQLite database.
class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  /// Builds a formatted JSON backup string from the database.
  Future<String> buildBackupJson() async {
    final data = await DatabaseHelper.instance.exportAll();
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Writes the JSON backup to disk and invokes the platform share sheet.
  Future<String> exportAndShareBackup() async {
    final jsonString = await buildBackupJson();
    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final fileName = 'mizan_backup_$stamp.json';
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(jsonString, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'نسخة احتياطية - تطبيق ميزان',
        text: 'ملف النسخة الاحتياطية لبيانات تطبيق ميزان القانوني.',
      ),
    );
    return file.path;
  }

  /// Lets the user pick a JSON backup file and imports it into SQLite.
  /// Returns the count of restored records, or null if canceled.
  Future<BackupImportResult?> pickAndImportBackup({
    bool replaceExisting = true,
  }) async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    final raw = utf8.decode(bytes);
    return importFromJsonString(raw, replaceExisting: replaceExisting);
  }

  /// Validates and imports a JSON backup string (also used by unit tests).
  Future<BackupImportResult> importFromJsonString(
    String jsonString, {
    bool replaceExisting = true,
  }) async {
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('بنية ملف النسخة الاحتياطية غير صالحة.');
    }
    if (decoded['app'] != 'mizan_legal') {
      throw const FormatException(
        'هذا الملف لا يبدو نسخة احتياطية صالحة من تطبيق ميزان.',
      );
    }

    await DatabaseHelper.instance.importAll(
      decoded,
      replaceExisting: replaceExisting,
    );

    final casesCount =
        (decoded['cases'] is List) ? (decoded['cases'] as List).length : 0;
    final decisionsCount = (decoded['decisions'] is List)
        ? (decoded['decisions'] as List).length
        : 0;
    final lawsCount =
        (decoded['laws'] is List) ? (decoded['laws'] as List).length : 0;

    return BackupImportResult(
      casesCount: casesCount,
      decisionsCount: decisionsCount,
      lawsCount: lawsCount,
    );
  }
}

class BackupImportResult {
  final int casesCount;
  final int decisionsCount;
  final int lawsCount;

  const BackupImportResult({
    required this.casesCount,
    required this.decisionsCount,
    required this.lawsCount,
  });

  int get total => casesCount + decisionsCount + lawsCount;
}
