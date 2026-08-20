import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/calculation_history.dart';

/// Local "backend" layer: a SQLite-backed data store for calculation
/// history. This is the persistence layer the rest of the app talks to
/// instead of touching sqflite directly.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'calculator_history.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            expression TEXT NOT NULL,
            result TEXT NOT NULL,
            timestamp INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertHistory(CalculationHistory history) async {
    final db = await database;
    return db.insert('history', history.toMap());
  }

  Future<List<CalculationHistory>> getHistory() async {
    final db = await database;
    final result = await db.query('history', orderBy: 'timestamp DESC');
    return result.map(CalculationHistory.fromMap).toList();
  }

  Future<int> deleteHistoryItem(int id) async {
    final db = await database;
    return db.delete('history', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearHistory() async {
    final db = await database;
    return db.delete('history');
  }
}
