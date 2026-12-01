import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Opens the app's SQLite database and creates tables on first run.
abstract final class AppDatabase {
  static const _name = 'news_app.db';
  static const _version = 1;

  static const savedArticlesTable = 'saved_articles';

  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? join(await f.getDatabasesPath(), _name);
    return f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(version: _version, onCreate: (db, _) => createTables(db)),
    );
  }

  static Future<void> createTables(Database db) => db.execute('''
    CREATE TABLE $savedArticlesTable (
      url          TEXT PRIMARY KEY,
      title        TEXT NOT NULL,
      source_name  TEXT NOT NULL,
      description  TEXT,
      content      TEXT,
      image_url    TEXT,
      published_at TEXT,
      saved_at     INTEGER NOT NULL
    )
  ''');
}
