import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/mistake.dart';

class MistakeRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<void> addRecitationMistake(int ayahId) async {
    final db = await _databaseService.database;
    await db.insert(
      'mistakes',
      {'ayah_id': ayahId, 'recitation_count': 0, 'exam_count': 0},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.rawUpdate(
      'UPDATE mistakes SET recitation_count = recitation_count + 1 WHERE ayah_id = ?',
      [ayahId],
    );
  }

  Future<void> addExamMistake(int ayahId) async {
    final db = await _databaseService.database;
    await db.insert(
      'mistakes',
      {'ayah_id': ayahId, 'recitation_count': 0, 'exam_count': 0},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.rawUpdate(
      'UPDATE mistakes SET exam_count = exam_count + 1 WHERE ayah_id = ?',
      [ayahId],
    );
  }

  Future<bool> hasMistake(int ayahId) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'mistakes',
      where: 'ayah_id = ?',
      whereArgs: [ayahId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<Mistake?> getMistake(int ayahId) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'mistakes',
      where: 'ayah_id = ?',
      whereArgs: [ayahId],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Mistake.fromMap(result.first);
  }

  Future<List<Mistake>> getAllMistakes() async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      'SELECT * FROM mistakes ORDER BY (recitation_count + exam_count) DESC',
    );
    return result.map(Mistake.fromMap).toList();
  }

  Future<int> getTotalMistakesCount() async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      'SELECT SUM(recitation_count + exam_count) AS total FROM mistakes'
    );
    return (result.first['total'] as int?) ?? 0;
  }

  Future<List<Map<String, dynamic>>> getMistakesWithAyah() async {
    final db = await _databaseService.database;
    return db.rawQuery('''
      SELECT q.sora_name, q.aya_no, q.aya_text, q.page, q.id AS ayah_id,
             m.recitation_count, m.exam_count,
             (m.recitation_count + m.exam_count) AS total
      FROM mistakes m
      JOIN quran q ON q.id = m.ayah_id
      ORDER BY total DESC
    ''');
  }
}