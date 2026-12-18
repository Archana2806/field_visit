import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class VisitDatabase {
  VisitDatabase({DatabaseFactory? factory, String? databasePath})
      : _factory = factory ?? databaseFactory,
        _databasePath = databasePath;

  final DatabaseFactory _factory;
  final String? _databasePath;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = _databasePath ??
        p.join(await _factory.getDatabasesPath(), 'field_visit.db');
    _database = await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(version: 1, onCreate: (db, _) async {
        await db.execute('''CREATE TABLE visits (
          id TEXT PRIMARY KEY,
          shop_name TEXT NOT NULL,
          outcome TEXT NOT NULL,
          note TEXT,
          created_at TEXT NOT NULL,
          sync_status TEXT NOT NULL,
          retry_count INTEGER NOT NULL DEFAULT 0,
          last_sync_attempt TEXT,
          synced_at TEXT,
          last_error TEXT
        )''');
        await db.execute('CREATE INDEX visits_created_at_idx ON visits(created_at)');
        await db.execute('CREATE INDEX visits_sync_status_idx ON visits(sync_status)');
      }),
    );
    return _database!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
