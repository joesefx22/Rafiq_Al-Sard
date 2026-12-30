import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/ayah.dart';

class QuranRepository {
  static final QuranRepository _instance = QuranRepository._internal();

  factory QuranRepository() => _instance;

  QuranRepository._internal() : _testDb = null;

  QuranRepository.withDatabase(Database database) : _testDb = database;

  final DatabaseService _databaseService = DatabaseService.instance;
  final Database? _testDb;

  Future<Database> get _db async => _testDb ?? _databaseService.database;

  final Map<int, List<Ayah>> _pageCache = {};
  final Map<int, Ayah> _ayahCache = {};
  final Map<int, List<Ayah>> _soraAyatFullCache = {};
  final Map<int, int> _jozzStartPageCache = {};
  List<Map<String, dynamic>>? _allSurahsCache;
  List<Map<String, dynamic>>? _surahStartPagesCache;

  /// Synchronous cache lookup for instant page rendering without flicker.
  List<Ayah>? getCachedPage(int page) => _pageCache[page];

  /// Synchronous cache lookup for an already-loaded ayah.
  Ayah? getCachedAyah(int id) => _ayahCache[id];

  /// Clears all in-memory caches (useful for tests or database resets).
  void clearCache() {
    _pageCache.clear();
    _ayahCache.clear();
    _soraAyatFullCache.clear();
    _jozzStartPageCache.clear();
    _allSurahsCache = null;
    _surahStartPagesCache = null;
  }

  Future<List<Ayah>> getPage(int page) async {
    final cached = _pageCache[page];
    if (cached != null) return cached;

    final db = await _db;
    final result = await db.query(
      'quran',
      where: 'page = ?',
      whereArgs: [page],
      orderBy: 'id ASC',
    );
    final ayat = List<Ayah>.unmodifiable(result.map(Ayah.fromMap));
    if (ayat.isNotEmpty) {
      _pageCache[page] = ayat;
      for (final ayah in ayat) {
        _ayahCache[ayah.id] = ayah;
      }
    }
    return ayat;
  }

  Future<Ayah?> getAyah(int id) async {
    final cached = _ayahCache[id];
    if (cached != null) return cached;

    final db = await _db;
    final result = await db.query(
      'quran',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    final ayah = Ayah.fromMap(result.first);
    _ayahCache[id] = ayah;
    return ayah;
  }

  Future<int?> getPageOfAyah(int sora, int ayahNo) async {
    final cachedSora = _soraAyatFullCache[sora];
    if (cachedSora != null) {
      for (final ayah in cachedSora) {
        if (ayah.ayaNo == ayahNo) return ayah.page;
      }
      return null;
    }

    final db = await _db;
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
    final cachedSora = _soraAyatFullCache[sora];
    if (cachedSora != null) {
      return cachedSora.map((e) => e.ayaNo).toList();
    }

    final db = await _db;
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
    if (_allSurahsCache != null) return _allSurahsCache!;

    final db = await _db;
    final result = await db.rawQuery('''
      SELECT DISTINCT sora, sora_name
      FROM quran
      ORDER BY sora ASC
    ''');
    if (result.isNotEmpty) {
      _allSurahsCache = List<Map<String, dynamic>>.unmodifiable(result);
      return _allSurahsCache!;
    }
    return result;
  }

  /// Returns every surah with its `sora` number, `sora_name`, and first `page`.
  Future<List<Map<String, dynamic>>> getSurahStartPages() async {
    if (_surahStartPagesCache != null) return _surahStartPagesCache!;

    final db = await _db;
    final result = await db.rawQuery('''
      SELECT sora, sora_name, MIN(page) AS page
      FROM quran
      GROUP BY sora, sora_name
      ORDER BY sora ASC
    ''');
    if (result.isNotEmpty) {
      _surahStartPagesCache = List<Map<String, dynamic>>.unmodifiable(result);
      return _surahStartPagesCache!;
    }
    return result;
  }

  /// Returns the first Mushaf page belonging to [jozz] (1..30).
  Future<int?> getJozzStartPage(int jozz) async {
    final cached = _jozzStartPageCache[jozz];
    if (cached != null) return cached;

    final db = await _db;
    final result = await db.rawQuery(
      'SELECT MIN(page) AS page FROM quran WHERE jozz = ?',
      [jozz],
    );
    if (result.isEmpty || result.first['page'] == null) return null;
    final page = (result.first['page'] as num).toInt();
    _jozzStartPageCache[jozz] = page;
    return page;
  }

  Future<List<Ayah>> getAyatOfSoraFull(int sora) async {
    final cached = _soraAyatFullCache[sora];
    if (cached != null) return cached;

    final db = await _db;
    final result = await db.query(
      'quran',
      where: 'sora = ?',
      whereArgs: [sora],
      orderBy: 'aya_no ASC',
    );
    final ayat = List<Ayah>.unmodifiable(result.map(Ayah.fromMap));
    if (ayat.isNotEmpty) {
      _soraAyatFullCache[sora] = ayat;
      for (final ayah in ayat) {
        _ayahCache[ayah.id] = ayah;
      }
    }
    return ayat;
  }
}
