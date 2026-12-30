import 'package:sqflite/sqflite.dart';

import '../../../core/database/attachment_model.dart';
import '../../../core/database/database_helper.dart';
import 'law_model.dart';

/// Data access repository for Laws/Codes articles and their PDF/image attachments.
class LawRepository {
  LawRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<List<LegalArticle>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('laws', orderBy: 'updated_at DESC, id DESC');
    final attachmentsByOwner = await _loadAttachmentsMap(db, 'law');

    return rows.map((row) {
      final id = row['id'] as int;
      return LegalArticle.fromMap(
        row,
        attachments: attachmentsByOwner[id] ?? const [],
      );
    }).toList();
  }

  Future<int> insert(LegalArticle article) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final map = article
        .copyWith(createdAt: now, updatedAt: now)
        .toMap()
      ..remove('id');
    final newId = await db.insert('laws', map);
    await _syncAttachments(db, newId, article.attachments);
    return newId;
  }

  Future<void> update(LegalArticle article) async {
    if (article.id == null) return;
    final db = await _dbHelper.database;
    final map = article.copyWith(updatedAt: DateTime.now()).toMap();
    await db.update(
      'laws',
      map,
      where: 'id = ?',
      whereArgs: [article.id],
    );
    await _syncAttachments(db, article.id!, article.attachments);
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(
        'attachments',
        where: 'owner_type = ? AND owner_id = ?',
        whereArgs: ['law', id],
      );
      await txn.delete('laws', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<void> _syncAttachments(
    Database db,
    int lawId,
    List<AttachmentModel> attachments,
  ) async {
    await db.delete(
      'attachments',
      where: 'owner_type = ? AND owner_id = ?',
      whereArgs: ['law', lawId],
    );
    for (final att in attachments) {
      final map = att
          .copyWith(ownerType: 'law', ownerId: lawId)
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
