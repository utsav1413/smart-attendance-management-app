import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/session.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'attendance_vault.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE attendance(
            id TEXT PRIMARY KEY,
            sessionId TEXT,
            sessionTitle TEXT,
            timestamp TEXT,
            isSynced INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  Future<void> saveAttendance(MeetingSession session) async {
    final db = await database;
    await db.insert(
      'attendance',
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'sessionId': session.id,
        'sessionTitle': session.title,
        'timestamp': DateTime.now().toIso8601String(),
        'isSynced': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getAttendanceRecords() async {
    final db = await database;
    return await db.query('attendance', orderBy: 'timestamp DESC');
  }

  Future<void> markAsSynced(String id) async {
    final db = await database;
    await db.update(
      'attendance',
      {'isSynced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
