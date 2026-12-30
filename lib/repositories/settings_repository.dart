import 'package:sqflite/sqflite.dart';
import '../core/app_design.dart';
import '../database/database_service.dart';

class SettingsRepository {
  static const String keyLastPage = 'last_page';
  static const String keyLastAyahId = 'last_ayah_id';
  static const String keyKhatmaNumber = 'khatma_number';
  static const String keyMushafTheme = 'mushaf_theme';
  static const String keyMushafFontSize = 'mushaf_font_size';
  static const String keySessionViewMode = 'session_view_mode';

  final DatabaseService _databaseService = DatabaseService.instance;
  final Database? _testDb;

  SettingsRepository({Database? database}) : _testDb = database;

  Future<Database> get _db async => _testDb ?? _databaseService.database;

  Future<String> getString(String key, String defaultValue) async {
    final db = await _db;
    final result = await db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (result.isEmpty) return defaultValue;
    final raw = result.first['value'];
    if (raw == null) return defaultValue;
    return raw.toString();
  }

  Future<void> setString(String key, String value) async {
    final db = await _db;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> _getInt(String key, int defaultValue) async {
    final raw = await getString(key, defaultValue.toString());
    return int.tryParse(raw) ?? defaultValue;
  }

  Future<double> _getDouble(String key, double defaultValue) async {
    final raw = await getString(key, defaultValue.toString());
    return double.tryParse(raw) ?? defaultValue;
  }

  Future<int> getLastPage() => _getInt(keyLastPage, 1);

  Future<void> saveLastPage(int page) =>
      setString(keyLastPage, page.toString());

  Future<int> getLastAyahId() => _getInt(keyLastAyahId, 1);

  Future<void> saveLastAyahId(int ayahId) =>
      setString(keyLastAyahId, ayahId.toString());

  Future<int> getKhatmaNumber() => _getInt(keyKhatmaNumber, 1);

  Future<void> incrementKhatma() async {
    final current = await getKhatmaNumber();
    await setString(keyKhatmaNumber, (current + 1).toString());
  }

  // Mushaf reader theme ('parchment', 'night', 'amoled')
  Future<String> getMushafTheme() => getString(keyMushafTheme, 'parchment');

  Future<void> setMushafTheme(String theme) =>
      setString(keyMushafTheme, theme);

  Future<MushafThemeMode> getMushafThemeMode() async =>
      MushafThemeMode.fromKey(await getMushafTheme());

  Future<void> setMushafThemeMode(MushafThemeMode mode) =>
      setMushafTheme(mode.storageKey);

  // Mushaf font size (default 24.0)
  Future<double> getMushafFontSize() => _getDouble(keyMushafFontSize, 24.0);

  Future<void> setMushafFontSize(double size) =>
      setString(keyMushafFontSize, size.toString());

  // Session view mode ('mushaf' or 'cards')
  Future<String> getSessionViewMode() =>
      getString(keySessionViewMode, 'mushaf');

  Future<void> setSessionViewMode(String mode) =>
      setString(keySessionViewMode, mode);
}
