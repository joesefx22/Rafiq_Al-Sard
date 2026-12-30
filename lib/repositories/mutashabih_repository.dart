import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/ayah.dart';

class MutashabihRepository {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Database? _testDb;

  MutashabihRepository({Database? database}) : _testDb = database;

  Future<Database> get _db async => _testDb ?? _databaseService.database;

  Future<int> createGroup({String? note, String? title}) async {
    final db = await _db;
    return await db.insert('mutashabihat_groups', {
      'note': note,
      'title': title,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> addAyahToGroup({
    required int groupId,
    required int ayahId,
  }) async {
    final db = await _db;
    await db.insert('mutashabihat_items', {
      'group_id': groupId,
      'ayah_id': ayahId,
    });
  }

  Future<List<int>> getGroupAyat(int groupId) async {
    final db = await _db;
    final result = await db.query(
      'mutashabihat_items',
      columns: ['ayah_id'],
      where: 'group_id = ?',
      whereArgs: [groupId],
      orderBy: 'id ASC',
    );
    return result.map((e) => (e['ayah_id'] as num).toInt()).toList();
  }

  Future<List<Ayah>> getGroupAyatFull(int groupId) async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT q.*
      FROM mutashabihat_items mi
      JOIN quran q ON q.id = mi.ayah_id
      WHERE mi.group_id = ?
      ORDER BY mi.id ASC
    ''', [groupId]);
    return result.map(Ayah.fromMap).toList();
  }

  Future<Map<int, List<Ayah>>> getAllGroupAyatMap() async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT mi.group_id, q.*
      FROM mutashabihat_items mi
      JOIN quran q ON q.id = mi.ayah_id
      ORDER BY mi.id ASC
    ''');
    final map = <int, List<Ayah>>{};
    for (final row in result) {
      final groupId = (row['group_id'] as num).toInt();
      map.putIfAbsent(groupId, () => []).add(Ayah.fromMap(row));
    }
    return map;
  }

  Future<List<Map<String, dynamic>>> getAllGroups() async {
    final db = await _db;
    return await db.query('mutashabihat_groups', orderBy: 'created_at DESC');
  }

  Future<void> updateGroup({
    required int groupId,
    String? title,
    String? note,
    required List<int> ayahIds,
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.update(
        'mutashabihat_groups',
        {
          'title': title,
          'note': note,
        },
        where: 'id = ?',
        whereArgs: [groupId],
      );
      await txn.delete(
        'mutashabihat_items',
        where: 'group_id = ?',
        whereArgs: [groupId],
      );
      for (final ayahId in ayahIds) {
        await txn.insert('mutashabihat_items', {
          'group_id': groupId,
          'ayah_id': ayahId,
        });
      }
    });
  }

  Future<void> deleteGroup(int groupId) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        'mutashabihat_items',
        where: 'group_id = ?',
        whereArgs: [groupId],
      );
      await txn.delete(
        'mutashabihat_groups',
        where: 'id = ?',
        whereArgs: [groupId],
      );
    });
  }

  Future<void> clearAllGroups() async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('mutashabihat_items');
      await txn.delete('mutashabihat_groups');
    });
  }
}
