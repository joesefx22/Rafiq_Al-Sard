import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/session.dart';

class SessionRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<int> createSession(Session session) async {
    final db = await _databaseService.database;
    return await db.insert('sessions', session.toMap());
  }

  Future<void> addMistakeToSession({
    required int sessionId,
    required int ayahId,
  }) async {
    final db = await _databaseService.database;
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
    final db = await _databaseService.database;
    final result = await db.query(
      'session_mistakes',
      columns: ['ayah_id'],
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
    return result.map((e) => e['ayah_id'] as int).toList();
  }

  Future<List<Session>> getAllSessions() async {
    final db = await _databaseService.database;
    final result = await db.query('sessions', orderBy: 'started_at DESC');
    return result.map(Session.fromMap).toList();
  }

  Future<Session?> getLastSession() async {
    final db = await _databaseService.database;
    final result = await db.query('sessions',
        orderBy: 'started_at DESC', limit: 1);
    if (result.isEmpty) return null;
    return Session.fromMap(result.first);
  }
}