import 'package:sqflite/sqflite.dart';

import '../../../core/database/attachment_model.dart';
import '../../../core/database/database_helper.dart';
import 'decision_model.dart';

/// Data access repository for Decisions/Precedents and their attachments.
class DecisionRepository {
  DecisionRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<List<LegalDecision>> getAll() async {
    final db = await _dbHelper.database;
    final rows =
        await db.query('decisions', orderBy: 'updated_at DESC, id DESC');
    final attachmentsByOwner = await _loadAttachmentsMap(db, 'decision');

    return rows.map((row) {
      final id = row['id'] as int;
      return LegalDecision.fromMap(
        row,
        attachments: attachmentsByOwner[id] ?? const [],
      );
    }).toList();
  }

  Future<int> insert(LegalDecision decision) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final map = decision
        .copyWith(createdAt: now, updatedAt: now)
        .toMap()
      ..remove('id');
    final newId = await db.insert('decisions', map);
    await _syncAttachments(db, newId, decision.attachments);
    return newId;
  }

  Future<void> update(LegalDecision decision) async {
    if (decision.id == null) return;
    final db = await _dbHelper.database;
    final map = decision.copyWith(updatedAt: DateTime.now()).toMap();
    await db.update(
      'decisions',
      map,
      where: 'id = ?',
      whereArgs: [decision.id],
    );
    await _syncAttachments(db, decision.id!, decision.attachments);
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(
        'attachments',
        where: 'owner_type = ? AND owner_id = ?',
        whereArgs: ['decision', id],
      );
      await txn.delete('decisions', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<void> _syncAttachments(
    Database db,
    int decisionId,
    List<AttachmentModel> attachments,
  ) async {
    await db.delete(
      'attachments',
      where: 'owner_type = ? AND owner_id = ?',
      whereArgs: ['decision', decisionId],
    );
    for (final att in attachments) {
      final map = att
          .copyWith(ownerType: 'decision', ownerId: decisionId)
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
