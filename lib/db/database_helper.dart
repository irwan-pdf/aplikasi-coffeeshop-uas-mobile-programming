import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/coffee_menu.dart';
import '../models/history_order.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // GANTI NAMA FILE JADI 'uas_final_fix.db' BIAR BENAR-BENAR BARU!
    String path = join(await getDatabasesPath(), 'uas_final_fix.db');

    return await openDatabase(
      path,
      version: 1, // Reset ke versi 1
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Tabel Kopi (PASTIKAN ADA isFavorite)
    await db.execute('''
      CREATE TABLE coffees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        description TEXT,
        price INTEGER,
        imageUrl TEXT,
        isFavorite INTEGER DEFAULT 0 
      )
    ''');

    // 2. Tabel User
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        password TEXT
      )
    ''');

    // 3. Tabel Riwayat
    await db.execute('''
      CREATE TABLE orders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        coffeeName TEXT,
        price INTEGER,
        imageUrl TEXT,
        date TEXT,
        status TEXT
      )
    ''');

    // Isi User Default
    await db.insert('users', {'username': 'admin', 'password': 'admin'});
    await db.insert('users', {'username': 'irwan', 'password': '123'});
  }

  // --- CRUD FUNCTIONS ---

  Future<int> insertCoffee(CoffeeMenu coffee) async {
    final db = await database;
    return await db.insert('coffees', coffee.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<CoffeeMenu>> getCoffees() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('coffees');
    return List.generate(maps.length, (i) => CoffeeMenu.fromMap(maps[i]));
  }

  Future<List<CoffeeMenu>> getFavoriteCoffees() async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('coffees', where: 'isFavorite = ?', whereArgs: [1]);
    return List.generate(maps.length, (i) => CoffeeMenu.fromMap(maps[i]));
  }

  Future<CoffeeMenu?> getCoffeeById(int id) async {
    final db = await database;
    List<Map<String, dynamic>> maps =
        await db.query('coffees', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return CoffeeMenu.fromMap(maps.first);
    return null;
  }

  Future<int> updateCoffee(CoffeeMenu coffee) async {
    final db = await database;
    return await db.update('coffees', coffee.toMap(),
        where: 'id = ?', whereArgs: [coffee.id]);
  }

  Future<void> toggleFavorite(int id, int currentStatus) async {
    final db = await database;
    int newStatus = currentStatus == 1 ? 0 : 1;
    await db.rawUpdate(
        'UPDATE coffees SET isFavorite = ? WHERE id = ?', [newStatus, id]);
  }

  Future<int> deleteCoffee(int id) async {
    final db = await database;
    return await db.delete('coffees', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> login(String username, String password) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users',
        where: 'username = ? AND password = ?',
        whereArgs: [username, password]);
    return maps.isNotEmpty;
  }

  Future<int> insertOrder(HistoryOrder order) async {
    final db = await database;
    return await db.insert('orders', order.toMap());
  }

  Future<List<HistoryOrder>> getOrders() async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('orders', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => HistoryOrder.fromMap(maps[i]));
  }

  Future<int> deleteOrder(int id) async {
    final db = await database;
    return await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }
}
