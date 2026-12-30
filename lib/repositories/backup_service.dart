import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_service.dart';

class BackupService {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Database? _testDb;
  final Future<Directory> Function()? _directoryProvider;

  BackupService({
    Database? database,
    Future<Directory> Function()? directoryProvider,
  })  : _testDb = database,
        _directoryProvider = directoryProvider;

  Future<Database> get _db async => _testDb ?? _databaseService.database;

  static const List<String> _userTables = [
    'sessions',
    'session_mistakes',
    'mistakes',
    'notes',
    'mutashabihat_groups',
    'mutashabihat_items',
    'settings',
  ];

  Future<Map<String, dynamic>> buildBackupPayload() async {
    final db = await _db;
    final data = <String, dynamic>{};
    for (final table in _userTables) {
      data[table] = await db.query(table);
    }

    return {
      'app': 'rafiq_al_sard',
      'version': '1.0.0',
      'exported_at': DateTime.now().toIso8601String(),
      'data': data,
    };
  }

  Future<Directory> _resolveExportDirectory() async {
    if (_directoryProvider != null) {
      return _directoryProvider();
    }
    try {
      final downloads = await getDownloadsDirectory();
      if (downloads != null) return downloads;
    } catch (_) {}
    return getApplicationDocumentsDirectory();
  }

  Future<String> exportJsonBackup() async {
    if (kIsWeb) {
      throw UnsupportedError('التصدير غير مدعوم على المتصفح حالياً');
    }

    final payload = await buildBackupPayload();
    final jsonText = const JsonEncoder.withIndent('  ').convert(payload);

    final targetDir = await _resolveExportDirectory();
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'rafiq_al_sard_backup_$timestamp.json';
    final filePath = p.join(targetDir.path, fileName);

    final file = File(filePath);
    await file.writeAsString(jsonText, encoding: utf8, flush: true);
    return filePath;
  }
}
