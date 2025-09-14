import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('market_prices.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE prices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT,
        category TEXT,
        item_name TEXT,
        unit TEXT,
        price TEXT,
        UNIQUE(date, category, item_name)
      )
    ''');
  }

  // Insert or update (upsert)
  Future<void> insertPrice(Map<String, dynamic> priceData) async {
    final db = await instance.database;
    await db.insert(
      'prices',
      priceData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get all prices for a specific date
  Future<List<Map<String, dynamic>>> getPricesByDate(String date) async {
    final db = await instance.database;
    return await db.query(
      'prices',
      where: 'date = ?',
      whereArgs: [date],
    );
  }

  // Get all prices for a specific category and date
  Future<List<Map<String, dynamic>>> getPricesByCategoryAndDate(String category, String date) async {
    final db = await instance.database;
    return await db.query(
      'prices',
      where: 'category = ? AND date = ?',
      whereArgs: [category, date],
    );
  }

  // Clear all records
  Future<void> clearPrices() async {
    final db = await instance.database;
    await db.delete('prices');
  }

  // ✅ FIXED: Delete all prices for a given category and date
  Future<void> deletePricesByCategoryAndDate(String category, String date) async {
    final db = await instance.database;
    await db.delete(
      'prices',
      where: 'category = ? AND date = ?',
      whereArgs: [category, date],
    );
  }
}