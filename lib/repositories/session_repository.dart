import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/ayah.dart';
import '../models/session.dart';

class SessionRepository {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Database? _testDb;

  SessionRepository({Database? database}) : _testDb = database;

  Future<Database> get _db async => _testDb ?? _databaseService.database;

  Future<int> createSession(Session session) async {
    final db = await _db;
    return await db.insert('sessions', session.toMap());
  }

  Future<void> deleteSession(int sessionId) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        'session_mistakes',
        where: 'session_id = ?',
        whereArgs: [sessionId],
      );
      await txn.delete(
        'sessions',
        where: 'id = ?',
        whereArgs: [sessionId],
      );
    });
  }

  Future<void> addMistakeToSession({
    required int sessionId,
    required int ayahId,
  }) async {
    final db = await _db;
    await db.insert(
      'session_mistakes',
      {
        'session_id': sessionId,
        'ayah_id': ayahId,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<int>> getSessionMistakes(int sessionId) async {
    final db = await _db;
    final result = await db.query(
      'session_mistakes',
      columns: ['ayah_id'],
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
    return result.map((e) => (e['ayah_id'] as num).toInt()).toList();
  }

  Future<List<Ayah>> getSessionMistakeAyat(int sessionId) async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT q.*
      FROM session_mistakes sm
      JOIN quran q ON q.id = sm.ayah_id
      WHERE sm.session_id = ?
      ORDER BY sm.id ASC
    ''', [sessionId]);
    return result.map(Ayah.fromMap).toList();
  }

  Future<List<Session>> getAllSessions() async {
    final db = await _db;
    final result = await db.query('sessions', orderBy: 'started_at DESC');
    return result.map(Session.fromMap).toList();
  }

  Future<Session?> getLastSession() async {
    final db = await _db;
    final result = await db.query(
      'sessions',
      orderBy: 'started_at DESC',
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Session.fromMap(result.first);
  }
}