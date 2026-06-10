import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'report.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE reports(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            imagePath TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  static Future<int> insert(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('reports', data);
  }

  static Future<List<Map<String, dynamic>>> getReports() async {
    final db = await database;

    return await db.query(
      'reports',
      orderBy: 'id DESC',
    );
  }

  static Future<int> delete(int id) async {
    final db = await database;

    return await db.delete(
      'reports',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}