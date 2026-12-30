import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import 'category_model.dart';

/// Data access repository for user-defined custom categories and folders.
class CategoryRepository {
  CategoryRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<List<CustomCategory>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'custom_categories',
      orderBy: 'scope ASC, name ASC',
    );
    return rows.map(CustomCategory.fromMap).toList();
  }

  Future<int> insert(CustomCategory category) async {
    final db = await _dbHelper.database;
    final map = category.toMap()..remove('id');
    return db.insert(
      'custom_categories',
      map,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete('custom_categories', where: 'id = ?', whereArgs: [id]);
  }
}
