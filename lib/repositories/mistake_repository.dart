import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/mistake.dart';

class MistakeRepository {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Database? _testDb;

  MistakeRepository({Database? database}) : _testDb = database;

  Future<Database> get _db async => _testDb ?? _databaseService.database;

  Future<void> addRecitationMistake(int ayahId) async {
    final db = await _db;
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

  Future<void> decrementRecitationMistake(int ayahId) async {
    final existing = await getMistake(ayahId);
    if (existing == null || existing.recitationCount <= 0) return;

    final db = await _db;
    final nextRecitation = existing.recitationCount - 1;
    if (nextRecitation <= 0 && existing.examCount <= 0) {
      await db.delete(
        'mistakes',
        where: 'ayah_id = ?',
        whereArgs: [ayahId],
      );
    } else {
      await db.update(
        'mistakes',
        {'recitation_count': nextRecitation},
        where: 'ayah_id = ?',
        whereArgs: [ayahId],
      );
    }
  }

  Future<void> deleteMistake(int ayahId) async {
    final db = await _db;
    await db.delete(
      'mistakes',
      where: 'ayah_id = ?',
      whereArgs: [ayahId],
    );
  }

  Future<void> clearAllMistakes() async {
    final db = await _db;
    await db.delete('mistakes');
  }

  Future<void> addExamMistake(int ayahId) async {
    final db = await _db;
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
    final db = await _db;
    final result = await db.query(
      'mistakes',
      where: 'ayah_id = ?',
      whereArgs: [ayahId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<Mistake?> getMistake(int ayahId) async {
    final db = await _db;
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
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT * FROM mistakes ORDER BY (recitation_count + exam_count) DESC',
    );
    return result.map(Mistake.fromMap).toList();
  }

  Future<int> getTotalMistakesCount() async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT SUM(recitation_count + exam_count) AS total FROM mistakes',
    );
    return (result.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<List<MistakeWithAyah>> getMistakesWithAyah() async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT m.ayah_id, m.recitation_count, m.exam_count,
             q.sora, q.sora_name, q.aya_no, q.aya_text, q.page, q.jozz,
             (m.recitation_count + m.exam_count) AS total
      FROM mistakes m
      JOIN quran q ON q.id = m.ayah_id
      ORDER BY total DESC, q.id ASC
    ''');
    return result.map(MistakeWithAyah.fromMap).toList();
  }
}