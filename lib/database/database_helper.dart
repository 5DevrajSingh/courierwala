import 'package:path/path.dart';

import 'package:sqflite/sqflite.dart';

import '../utility/AppStrings.dart';

class DatabaseHelper {
  static Database? _database;
  static final DatabaseHelper instance = DatabaseHelper._init();

  DatabaseHelper._init();

  Future<Database> get database async {
    _database ??= await _initDB('${AppStrings.appName}.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // 👉 CREATE TABLE
  Future _createDB(Database db, int version) async {
    // USERS TABLE
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT,
        phone TEXT,
        address TEXT
      )
    ''');

    // 📦 ORDERS TABLE
    await db.execute('''
  CREATE TABLE orders(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    userName TEXT,
    userPhone TEXT,
    pickup TEXT,
    dropAddress TEXT,
    fare REAL,
    pickupTime TEXT,
    dropTime TEXT,
    status TEXT,
    steps TEXT  -- 🔥 IMPORTANT (JSON store hoga)
  )
''');


  }

  // 👉 HANDLE UPDATE (important)
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("ALTER TABLE users ADD COLUMN address TEXT");
    }
  }
}