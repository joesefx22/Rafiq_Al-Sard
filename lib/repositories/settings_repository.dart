import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';

class SettingsRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<int> getLastPage() async {
    final db = await _databaseService.database;
    final result = await db.query('settings',
        where: 'key = ?', whereArgs: ['last_page'], limit: 1);
    return int.parse(result.first['value'] as String);
  }

  Future<void> saveLastPage(int page) async {
    final db = await _databaseService.database;
    await db.update('settings', {'value': page.toString()},
        where: 'key = ?', whereArgs: ['last_page']);
  }

  Future<int> getLastAyahId() async {
    final db = await _databaseService.database;
    final result = await db.query('settings',
        where: 'key = ?', whereArgs: ['last_ayah_id'], limit: 1);
    return int.parse(result.first['value'] as String);
  }

  Future<void> saveLastAyahId(int ayahId) async {
    final db = await _databaseService.database;
    await db.update('settings', {'value': ayahId.toString()},
        where: 'key = ?', whereArgs: ['last_ayah_id']);
  }

  Future<int> getKhatmaNumber() async {
    final db = await _databaseService.database;
    final result = await db.query('settings',
        where: 'key = ?', whereArgs: ['khatma_number'], limit: 1);
    return int.parse(result.first['value'] as String);
  }

  Future<void> incrementKhatma() async {
    final current = await getKhatmaNumber();
    final db = await _databaseService.database;
    await db.update('settings', {'value': (current + 1).toString()},
        where: 'key = ?', whereArgs: ['khatma_number']);
  }
}