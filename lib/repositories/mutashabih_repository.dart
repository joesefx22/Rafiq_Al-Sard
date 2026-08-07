import '../database/database_service.dart';

class MutashabihRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<int> createGroup({String? note, String? title}) async {
    final db = await _databaseService.database;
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
    final db = await _databaseService.database;
    await db.insert('mutashabihat_items', {
      'group_id': groupId,
      'ayah_id': ayahId,
    });
  }

  Future<List<int>> getGroupAyat(int groupId) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'mutashabihat_items',
      columns: ['ayah_id'],
      where: 'group_id = ?',
      whereArgs: [groupId],
      orderBy: 'id ASC',
    );
    return result.map((e) => e['ayah_id'] as int).toList();
  }

  Future<List<Map<String, dynamic>>> getAllGroups() async {
    final db = await _databaseService.database;
    return await db.query('mutashabihat_groups', orderBy: 'created_at DESC');
  }

  Future<void> deleteGroup(int groupId) async {
    final db = await _databaseService.database;
    await db.delete('mutashabihat_items',
        where: 'group_id = ?', whereArgs: [groupId]);
    await db.delete('mutashabihat_groups',
        where: 'id = ?', whereArgs: [groupId]);
  }
}