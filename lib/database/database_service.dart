import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'migrations.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _database;
  Future<Database>? _initFuture;
  bool _ffiInitialized = false;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _initFuture ??= _initDatabase();
    try {
      _database = await _initFuture!;
      return _database!;
    } catch (_) {
      _initFuture = null;
      rethrow;
    }
  }

  Future<Database> _initDatabase() async {
    // Web platform
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return databaseFactory.openDatabase(
        'quran.db',
        options: OpenDatabaseOptions(
          version: Migrations.version,
          onCreate: (db, version) async {
            await Migrations.createTables(db);
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            await Migrations.createTables(db);
          },
          onOpen: (db) async {
            await Migrations.createTables(db);
          },
        ),
      );
    }

    // Desktop platforms (Windows, Linux, macOS)
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      if (!_ffiInitialized) {
        sqfliteFfiInit();
        _ffiInitialized = true;
      }
      databaseFactory = databaseFactoryFfi;
    }

    final documentsDir = await getApplicationDocumentsDirectory();
    final path = join(documentsDir.path, 'quran.db');

    final dbFile = File(path);
    final exists = await dbFile.exists();
    if (!exists) {
      await dbFile.parent.create(recursive: true);
      final data = await rootBundle.load('assets/db/quran.db');
      final bytes = data.buffer.asUint8List();
      await dbFile.writeAsBytes(bytes, flush: true);
    }

    return openDatabase(
      path,
      version: Migrations.version,
      onCreate: (db, version) async {
        await Migrations.createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await Migrations.createTables(db);
      },
      onOpen: (db) async {
        await Migrations.createTables(db);
      },
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    _initFuture = null;
  }
}
