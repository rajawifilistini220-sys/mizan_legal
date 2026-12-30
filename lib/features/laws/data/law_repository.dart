import '../../../core/database/database_helper.dart';
import 'law_model.dart';

/// Data access repository for Laws/Codes articles.
class LawRepository {
  LawRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<List<LegalArticle>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('laws', orderBy: 'updated_at DESC, id DESC');
    return rows.map(LegalArticle.fromMap).toList();
  }

  Future<int> insert(LegalArticle article) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final map = article
        .copyWith(createdAt: now, updatedAt: now)
        .toMap()
      ..remove('id');
    return db.insert('laws', map);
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
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete('laws', where: 'id = ?', whereArgs: [id]);
  }
}
