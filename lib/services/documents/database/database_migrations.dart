import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

/// Applies schema upgrades without destroying existing document rows.
abstract final class DatabaseMigrations {
  /// Runs when [oldVersion] < [newVersion]. Version 1 has no prior upgrades.
  static Future<void> onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Future migrations: add sequential steps here, e.g.
    // if (oldVersion < 2) { await _migrateToV2(db); }
    // Do not drop tables that hold user documents.
    if (oldVersion < DatabaseSchema.version &&
        newVersion >= DatabaseSchema.version) {
      // No-op for v1 baseline; reserved for forward-compatible structure.
    }
  }

  static Future<void> onCreate(Database db, int version) async {
    await db.execute(DatabaseSchema.createDocuments);
    await db.execute(DatabaseSchema.createPages);
    await db.execute(DatabaseSchema.indexDocumentsUpdatedAt);
    await db.execute(DatabaseSchema.indexDocumentsTitle);
    await db.execute(DatabaseSchema.indexPagesDocumentId);
    await db.execute(DatabaseSchema.indexPagesPageIndex);
  }
}
