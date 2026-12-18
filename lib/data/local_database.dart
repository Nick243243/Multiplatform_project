import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class LocalDatabase {
  LocalDatabase({DatabaseFactory? factory, this.path = 'focusquest.db'})
      : _factory =
            factory ?? (kIsWeb ? databaseFactoryFfiWeb : databaseFactory);

  final DatabaseFactory _factory;
  final String path;
  Future<Database>? _opening;

  Future<Database> get connection => _opening ??= _open();

  Future<Database> _open() async {
    try {
      return await _factory.openDatabase(path,
          options: OpenDatabaseOptions(
            version: 3,
            onCreate: (db, version) => _migrate(db, 0, version),
            onUpgrade: _migrate,
          ));
    } catch (_) {
      // Allow the loading error's Retry action to open a fresh connection.
      _opening = null;
      rethrow;
    }
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    if (from < 1) {
      await db.execute(
          'CREATE TABLE quests (id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
      await db.execute('''CREATE TABLE results (
        id TEXT PRIMARY KEY, ended_at INTEGER NOT NULL, payload TEXT NOT NULL
      )''');
    }
    if (from < 2) {
      // A single slot prevents two simultaneous starts, including across web tabs.
      await db.execute('''CREATE TABLE active_session (
        slot INTEGER PRIMARY KEY CHECK (slot = 1),
        id TEXT NOT NULL, payload TEXT NOT NULL
      )''');
    }
    if (from < 3) {
      // Older results predate server registration and remain personal.
      await db.execute(
          'ALTER TABLE results ADD COLUMN sync_pending INTEGER NOT NULL DEFAULT 0');
    }
  }

  Future<void> close() async {
    final db = await _opening;
    _opening = null;
    await db?.close();
  }
}
