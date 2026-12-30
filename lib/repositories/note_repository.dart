import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/note.dart';

class NoteRepository {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Database? _testDb;

  NoteRepository({Database? database}) : _testDb = database;

  Future<Database> get _db async => _testDb ?? _databaseService.database;

  Future<void> saveNote({
    required int ayahId,
    required String content,
  }) async {
    final db = await _db;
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
    final db = await _db;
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
    final db = await _db;
    final result = await db.query('notes', orderBy: 'updated_at DESC');
    return result.map(Note.fromMap).toList();
  }

  Future<List<NoteWithAyah>> getNotesWithAyah() async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT n.ayah_id, n.content, n.updated_at,
             q.sora, q.sora_name, q.aya_no, q.aya_text, q.page, q.jozz
      FROM notes n
      JOIN quran q ON q.id = n.ayah_id
      ORDER BY n.updated_at DESC
    ''');
    return result.map(NoteWithAyah.fromMap).toList();
  }

  Future<void> deleteNote(int ayahId) async {
    final db = await _db;
    await db.delete('notes', where: 'ayah_id = ?', whereArgs: [ayahId]);
  }
}