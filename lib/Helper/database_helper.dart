import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _database;
  static const String history = "sendreciverhistory";

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'sendreciverhistory.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            filename TEXT NOT NULL,
            filepath TEXT NOT NULL,
            datetime TEXT NOT NULL,
            issent TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertHistory(String filename, String filepath, String dateTime, String issent) async {
    final db = await database;
    return await db.insert(
      history,
      {'filename': filename, 'filepath': filepath, 'datetime': dateTime, 'issent': issent},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    final db = await database;
    return await db.query(history, orderBy: "id DESC");
  }

  Future<List<Map<String, dynamic>>> getAllDateCounts() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT SUBSTR(created_at, 1, 10) as date, COUNT(*) as count
      FROM history
      GROUP BY datetime
      ORDER BY datetime ASC
    ''');
  }
}