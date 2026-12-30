import 'package:sqflite/sqflite.dart';

import '../../../core/database/attachment_model.dart';
import '../../../core/database/database_helper.dart';
import 'case_model.dart';

/// Data access repository for Cases and their linked attachments.
class CaseRepository {
  CaseRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<List<LegalCase>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('cases', orderBy: 'updated_at DESC, id DESC');
    final attachmentsByOwner = await _loadAttachmentsMap(db, 'case');

    return rows.map((row) {
      final id = row['id'] as int;
      return LegalCase.fromMap(
        row,
        attachments: attachmentsByOwner[id] ?? const [],
      );
    }).toList();
  }

  Future<LegalCase?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('cases', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    final attachmentRows = await db.query(
      'attachments',
      where: 'owner_type = ? AND owner_id = ?',
      whereArgs: ['case', id],
      orderBy: 'created_at DESC',
    );
    final attachments =
        attachmentRows.map(AttachmentModel.fromMap).toList(growable: false);
    return LegalCase.fromMap(rows.first, attachments: attachments);
  }

  Future<int> insert(LegalCase legalCase) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final map = legalCase
        .copyWith(createdAt: now, updatedAt: now)
        .toMap()
      ..remove('id');
    final newId = await db.insert('cases', map);
    await _syncAttachments(db, newId, legalCase.attachments);
    return newId;
  }

  Future<void> update(LegalCase legalCase) async {
    if (legalCase.id == null) return;
    final db = await _dbHelper.database;
    final map = legalCase.copyWith(updatedAt: DateTime.now()).toMap();
    await db.update(
      'cases',
      map,
      where: 'id = ?',
      whereArgs: [legalCase.id],
    );
    await _syncAttachments(db, legalCase.id!, legalCase.attachments);
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(
        'attachments',
        where: 'owner_type = ? AND owner_id = ?',
        whereArgs: ['case', id],
      );
      await txn.delete('cases', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<void> _syncAttachments(
    Database db,
    int caseId,
    List<AttachmentModel> attachments,
  ) async {
    await db.delete(
      'attachments',
      where: 'owner_type = ? AND owner_id = ?',
      whereArgs: ['case', caseId],
    );
    for (final att in attachments) {
      final map = att
          .copyWith(ownerType: 'case', ownerId: caseId)
          .toMap()
        ..remove('id');
      await db.insert('attachments', map);
    }
  }

  Future<Map<int, List<AttachmentModel>>> _loadAttachmentsMap(
    Database db,
    String ownerType,
  ) async {
    final rows = await db.query(
      'attachments',
      where: 'owner_type = ?',
      whereArgs: [ownerType],
      orderBy: 'created_at DESC',
    );
    final map = <int, List<AttachmentModel>>{};
    for (final row in rows) {
      final att = AttachmentModel.fromMap(row);
      map.putIfAbsent(att.ownerId, () => []).add(att);
    }
    return map;
  }
}
