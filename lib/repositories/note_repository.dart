import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/note.dart';

class NoteRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<void> saveNote({
    required int ayahId,
    required String content,
  }) async {
    final db = await _databaseService.database;
    await db.insert(
      'notes',
      {
        'ayah_id': ayahId,
        'content': content,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Note?> getNote(int ayahId) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'notes',
      where: 'ayah_id = ?',
      whereArgs: [ayahId],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Note.fromMap(result.first);
  }

  Future<List<Note>> getAllNotes() async {
    final db = await _databaseService.database;
    final result = await db.query('notes', orderBy: 'updated_at DESC');
    return result.map(Note.fromMap).toList();
  }

  Future<void> deleteNote(int ayahId) async {
    final db = await _databaseService.database;
    await db.delete('notes', where: 'ayah_id = ?', whereArgs: [ayahId]);
  }
}