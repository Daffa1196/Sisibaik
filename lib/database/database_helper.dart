
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/chat_message.dart';
import '../models/food_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sisabaik.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE makanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        deskripsi TEXT,
        lokasi TEXT,
        kategori TEXT,
        emoji TEXT,
        batasWaktu TEXT,
        porsi INTEGER,
        status TEXT,
        pemilikId TEXT NOT NULL DEFAULT 'komunitas',
        nomorTelepon TEXT NOT NULL DEFAULT ''
      )
    ''');

    await _buatTabelPesan(db);
  }

  Future<void> _buatTabelPesan(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pesan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        roomId TEXT NOT NULL,
        pengirimId TEXT NOT NULL,
        pesan TEXT NOT NULL,
        waktu TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE makanan ADD COLUMN pemilikId TEXT NOT NULL DEFAULT 'komunitas'",
      );
    }

    if (oldVersion < 3) {
      await _buatTabelPesan(db);
    }

    if (oldVersion < 4) {
      await db.execute(
        "ALTER TABLE makanan ADD COLUMN nomorTelepon TEXT NOT NULL DEFAULT ''",
      );
    }
  }

  // CRUD MAKANAN
  Future<int> insertMakanan(FoodItem makanan) async {
    final db = await instance.database;
    return db.insert('makanan', makanan.toMap());
  }

  Future<List<FoodItem>> getSemuaMakanan() async {
    final db = await instance.database;
    final result = await db.query('makanan', orderBy: 'id DESC');
    return result.map((data) => FoodItem.fromMap(data)).toList();
  }

  // MENCARI MAKANAN BERDASARKAN ID
  Future<FoodItem?> getMakananById(int id) async {
    final db = await instance.database;

    final result = await db.query(
      'makanan',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return FoodItem.fromMap(result.first);
  }

  // MENCARI MAKANAN BERDASARKAN NAMA
  Future<List<FoodItem>> cariMakanan(String kataKunci) async {
    final db = await instance.database;

    final keyword = kataKunci.trim();

    if (keyword.isEmpty) {
      return getSemuaMakanan();
    }

    final result = await db.query(
      'makanan',
      where: 'nama LIKE ?',
      whereArgs: ['%$keyword%'],
      orderBy: 'id DESC',
    );

    return result.map((data) => FoodItem.fromMap(data)).toList();
  }

  // MEMFILTER MAKANAN BERDASARKAN STATUS
  Future<List<FoodItem>> getMakananByStatus(String status) async {
    final db = await instance.database;

    final result = await db.query(
      'makanan',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'id DESC',
    );

    return result.map((data) => FoodItem.fromMap(data)).toList();
  }

  Future<int> updateMakanan(FoodItem makanan) async {
    final db = await instance.database;
    return db.update(
      'makanan',
      makanan.toMap(),
      where: 'id = ?',
      whereArgs: [makanan.id],
    );
  }

  Future<int> hapusMakanan(int id) async {
    final db = await instance.database;
    return db.delete(
      'makanan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // FITUR CHAT LOKAL
  Future<int> kirimPesan(ChatMessage pesan) async {
    final db = await instance.database;
    return db.insert('pesan', pesan.toMap());
  }

  Future<List<ChatMessage>> getPesan(String roomId) async {
    final db = await instance.database;
    final result = await db.query(
      'pesan',
      where: 'roomId = ?',
      whereArgs: [roomId],
      orderBy: 'id ASC',
    );

    return result.map((data) => ChatMessage.fromMap(data)).toList();
  }

  Future<void> closeDatabase() async {
    final db = await instance.database;
    await db.close();
    _database = null;
  }
}
