import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> getDb() async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  static Future<Database> initDb() async {
    String path = join(await getDatabasesPath(), 'notes.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes (
            id TEXT PRIMARY KEY,
            title TEXT,
            content TEXT,
            date TEXT,
            liked INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE sync_queue (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            action TEXT,
            data TEXT,
            status TEXT
          )
        ''');
      },
    );
  }

  static Future<void> addToQueue(String action, String data) async {
    final db = await getDb();
    await db.insert('sync_queue', {
      "action": action,
      "data": data,
      "status": "pending",
    });
  }

  static Future<List<Map<String, dynamic>>> getPendingQueue() async {
    final db = await getDb();
    return await db.query(
      "sync_queue",
      where: "status = ?",
      whereArgs: ["pending"],
    );
  }

  static Future<void> markSynced(int id) async {
    final db = await getDb();
    await db.update("sync_queue", {"status": "done"}, where: "id = ?", whereArgs: [id]);
  }

  static Future<void> markFailed(int id) async {
    final db = await getDb();
    await db.update("sync_queue", {"status": "failed"}, where: "id = ?", whereArgs: [id]);
  }
}