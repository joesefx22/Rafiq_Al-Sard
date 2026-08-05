import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/ayah.dart';

class QuranRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<List<Ayah>> getPage(int page) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'quran',
      where: 'page = ?',
      whereArgs: [page],
      orderBy: 'id ASC',
    );
    return result.map(Ayah.fromMap).toList();
  }

  Future<Ayah?> getAyah(int id) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'quran',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Ayah.fromMap(result.first);
  }

  Future<int?> getPageOfAyah(int sora, int ayahNo) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'quran',
      columns: ['page'],
      where: 'sora = ? AND aya_no = ?',
      whereArgs: [sora, ayahNo],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return result.first['page'] as int;
  }

  Future<List<int>> getAyatOfSora(int sora) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'quran',
      columns: ['aya_no'],
      where: 'sora = ?',
      whereArgs: [sora],
      orderBy: 'aya_no ASC',
    );
    return result.map((e) => e['aya_no'] as int).toList();
  }

  Future<List<Map<String, dynamic>>> getAllSurahs() async {
    final db = await _databaseService.database;
    return db.rawQuery('''
      SELECT DISTINCT sora, sora_name
      FROM quran
      ORDER BY sora ASC
    ''');
  }

  Future<List<Ayah>> getAyatOfSoraFull(int sora) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'quran',
      where: 'sora = ?',
      whereArgs: [sora],
      orderBy: 'aya_no ASC',
    );
    return result.map(Ayah.fromMap).toList();
  }
}