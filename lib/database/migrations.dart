import 'package:sqflite/sqflite.dart';

class Migrations {
  Migrations._();

  static const int version = 2;

  static Future<void> createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        started_at TEXT NOT NULL,
        ended_at TEXT NOT NULL,
        start_page INTEGER NOT NULL,
        end_page INTEGER NOT NULL,
        end_sora INTEGER NOT NULL,
        end_ayah INTEGER NOT NULL,
        duration_seconds INTEGER NOT NULL,
        pages_count INTEGER NOT NULL,
        jozz_count REAL NOT NULL,
        minutes_per_jozz REAL NOT NULL,
        mistakes_count INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS session_mistakes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER NOT NULL,
        ayah_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        UNIQUE(session_id, ayah_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS mistakes (
        ayah_id INTEGER PRIMARY KEY,
        recitation_count INTEGER NOT NULL DEFAULT 0,
        exam_count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS notes (
        ayah_id INTEGER PRIMARY KEY,
        content TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS mutashabihat_groups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        note TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS mutashabihat_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_id INTEGER NOT NULL,
        ayah_id INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // ترقية من الإصدار 1 إلى 2 (إضافة عمود title إن لم يكن موجوداً)
    try {
      await db.execute('ALTER TABLE mutashabihat_groups ADD COLUMN title TEXT');
    } catch (_) {}

    await _insertDefaultSettings(db);
  }

  static Future<void> _insertDefaultSettings(Database db) async {
    await db.insert(
      'settings',
      {'key': 'last_page', 'value': '1'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.insert(
      'settings',
      {'key': 'last_ayah_id', 'value': '1'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.insert(
      'settings',
      {'key': 'khatma_number', 'value': '1'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }
}