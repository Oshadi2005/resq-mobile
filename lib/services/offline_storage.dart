import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class OfflineStorage {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'hersafe.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE reports(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            incidentType TEXT,
            numberOfPeople INTEGER,
            severity INTEGER,
            latitude REAL,
            longitude REAL,
            timestamp TEXT,
            photoPath TEXT,
            needsFood INTEGER,
            needsWater INTEGER,
            needsMedicine INTEGER,
            needsSanitaryNapkins INTEGER,
            status TEXT,
            synced INTEGER
          )
        ''');
      },
    );
  }

  Future<void> saveReport(Map<String, dynamic> report) async {
    final db = await database;
    await db.insert('reports', {
      ...report,
      'synced': 0, // false
    });
  }

  Future<List<Map<String, dynamic>>> getPendingReports() async {
    final db = await database;
    return await db.query('reports', where: 'synced = ?', whereArgs: [0]);
  }

  Future<void> markReportAsSynced(int id) async {
    final db = await database;
    await db.update('reports', {'synced': 1}, where: 'id = ?', whereArgs: [id]);
  }
}
