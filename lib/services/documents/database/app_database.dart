import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'database_migrations.dart';
import 'database_schema.dart';

/// Single reusable SQLite connection for SnapText documents.
class AppDatabase {
  AppDatabase({this.databaseFactory, this.databaseFilePath});

  /// Override for tests (e.g. sqflite_common_ffi).
  final DatabaseFactory? databaseFactory;

  /// Absolute path override for tests; when null uses app documents dir.
  final String? databaseFilePath;

  Database? _db;
  Future<Database>? _opening;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) return existing;
    return _opening ??= _open().whenComplete(() {
      _opening = null;
    });
  }

  Future<Database> _open() async {
    final path = databaseFilePath ?? await _defaultPath();
    final options = OpenDatabaseOptions(
      version: DatabaseSchema.version,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: DatabaseMigrations.onCreate,
      onUpgrade: DatabaseMigrations.onUpgrade,
    );

    final Database db;
    final customFactory = databaseFactory;
    if (customFactory != null) {
      db = await customFactory.openDatabase(path, options: options);
    } else {
      db = await openDatabase(
        path,
        version: options.version,
        onConfigure: options.onConfigure,
        onCreate: options.onCreate,
        onUpgrade: options.onUpgrade,
      );
    }
    _db = db;
    return db;
  }

  Future<String> _defaultPath() async {
    final docs = await getApplicationDocumentsDirectory();
    return p.join(docs.path, 'SnapText', DatabaseSchema.databaseFileName);
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
