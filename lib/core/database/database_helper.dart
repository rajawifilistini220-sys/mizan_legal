import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'seed_data.dart';

/// Singleton SQLite helper for 100% offline local storage.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const int _dbVersion = 1;
  static const String _dbName = 'mizan_legal.db';

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    _database = await _initDatabase();
    return _database!;
  }

  /// Allows injecting an in-memory/FFI database for automated testing.
  Future<void> setTestDatabase(Database db) async {
    _database = db;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: createSchema,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  /// Creates all tables and indices. Public for test database setup.
  static Future<void> createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cases (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        case_number TEXT NOT NULL,
        client_parties TEXT NOT NULL,
        court TEXT NOT NULL,
        case_type TEXT NOT NULL,
        next_hearing_date TEXT,
        reminder_enabled INTEGER NOT NULL DEFAULT 1,
        status TEXT NOT NULL,
        folder TEXT,
        tags TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE decisions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        decision_number TEXT NOT NULL,
        issuing_court TEXT NOT NULL,
        decision_date TEXT,
        legal_principle TEXT NOT NULL,
        category TEXT,
        tags TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE laws (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        law_name TEXT NOT NULL,
        article_number TEXT NOT NULL,
        article_text TEXT NOT NULL,
        personal_notes TEXT,
        category TEXT NOT NULL,
        tags TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE attachments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner_type TEXT NOT NULL,
        owner_id INTEGER NOT NULL,
        file_name TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_type TEXT NOT NULL,
        size_bytes INTEGER,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE custom_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        scope TEXT NOT NULL,
        color_hex TEXT NOT NULL,
        created_at TEXT NOT NULL,
        UNIQUE(name, scope)
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_cases_status ON cases(status)',
    );
    await db.execute(
      'CREATE INDEX idx_cases_hearing ON cases(next_hearing_date)',
    );
    await db.execute(
      'CREATE INDEX idx_attachments_owner ON attachments(owner_type, owner_id)',
    );
    await db.execute(
      'CREATE INDEX idx_laws_category ON laws(category)',
    );
    await db.execute(
      'CREATE INDEX idx_decisions_category ON decisions(category)',
    );
  }

  /// Inserts realistic Arabic starter entries once when the DB is brand new.
  Future<void> seedIfEmpty() async {
    final db = await database;
    final casesCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM cases'),
        ) ??
        0;
    final decisionsCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM decisions'),
        ) ??
        0;
    final lawsCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM laws'),
        ) ??
        0;

    if (casesCount == 0 && decisionsCount == 0 && lawsCount == 0) {
      await SeedData.insertInitialData(db);
    }
  }

  /// Exports all tables as a JSON-serializable map for local backup.
  Future<Map<String, dynamic>> exportAll() async {
    final db = await database;
    return {
      'app': 'mizan_legal',
      'schema_version': _dbVersion,
      'exported_at': DateTime.now().toIso8601String(),
      'cases': await db.query('cases', orderBy: 'id ASC'),
      'decisions': await db.query('decisions', orderBy: 'id ASC'),
      'laws': await db.query('laws', orderBy: 'id ASC'),
      'attachments': await db.query('attachments', orderBy: 'id ASC'),
      'custom_categories':
          await db.query('custom_categories', orderBy: 'id ASC'),
    };
  }

  /// Restores database contents atomically from a validated backup map.
  Future<void> importAll(
    Map<String, dynamic> payload, {
    bool replaceExisting = true,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      if (replaceExisting) {
        await txn.delete('attachments');
        await txn.delete('cases');
        await txn.delete('decisions');
        await txn.delete('laws');
        await txn.delete('custom_categories');
      }

      for (final table in [
        'cases',
        'decisions',
        'laws',
        'attachments',
        'custom_categories',
      ]) {
        final rows = payload[table];
        if (rows is List) {
          for (final row in rows) {
            if (row is Map) {
              final map = Map<String, dynamic>.from(row);
              if (!replaceExisting) {
                map.remove('id');
              }
              await txn.insert(
                table,
                map,
                conflictAlgorithm: ConflictAlgorithm.replace,
              );
            }
          }
        }
      }
    });
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
