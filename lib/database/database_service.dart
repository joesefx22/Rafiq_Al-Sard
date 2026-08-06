import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'migrations.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // --- فرع الويب ---
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      final db = await databaseFactory.openDatabase(
        'quran.db',
        options: OpenDatabaseOptions(
          version: Migrations.version,
          onCreate: (db, version) async {
            await Migrations.createTables(db);
          },
          onOpen: (db) async {
            await Migrations.createTables(db);
          },
        ),
      );
      return db;
    }

    // --- فرع الموبايل ---
    final documentsDir = await getApplicationDocumentsDirectory();
    final path = join(documentsDir.path, 'quran.db');

    final exists = await File(path).exists();
    if (!exists) {
      final data = await rootBundle.load('assets/db/quran.db');
      final bytes = data.buffer.asUint8List();
      await File(path).writeAsBytes(bytes, flush: true);
    }

    final db = await openDatabase(
      path,
      version: Migrations.version,
      onCreate: (db, version) async {
        await Migrations.createTables(db);
      },
      onOpen: (db) async {
        await Migrations.createTables(db);
      },
    );
    return db;
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}