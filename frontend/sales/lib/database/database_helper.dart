import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static const String _dbName = 'sales.db';
  static const int _version = 3;
  static const String _table = 'clients';
  static const String _supplierTable = 'suppliers';

  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), _dbName);
    return await openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_table (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        name             TEXT NOT NULL,
        document_number  TEXT NOT NULL,
        is_synced        INTEGER NOT NULL DEFAULT 0,
        server_id        INTEGER
      )
    ''');
    await _createSupplierTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE $_table ADD COLUMN server_id INTEGER');
    }
    if (oldVersion < 3) {
      await _createSupplierTable(db);
    }
  }

  Future<void> _createSupplierTable(Database db) async {
    await db.execute('''
      CREATE TABLE $_supplierTable (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre      TEXT NOT NULL,
        ruc         TEXT NOT NULL,
        telefono    TEXT NOT NULL,
        is_synced   INTEGER NOT NULL DEFAULT 0,
        server_id   INTEGER
      )
    ''');
  }

  // ───────────────────────── Clientes ─────────────────────────

  Future<int> insert(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert(_table, row);
  }

  Future<int> update(int id, Map<String, dynamic> row) async {
    final db = await database;
    return await db.update(
      _table,
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> queryAll() async {
    final db = await database;
    return await db.query(_table, orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> queryPending() async {
    final db = await database;
    return await db.query(
      _table,
      where: 'is_synced = ?',
      whereArgs: [0],
    );
  }

  Future<int> updateSynced(int id, int serverId) async {
    final db = await database;
    return await db.update(
      _table,
      {'is_synced': 1, 'server_id': serverId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateSyncedOnly(int id) async {
    final db = await database;
    return await db.update(
      _table,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete(
      _table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAll() async {
    final db = await database;
    await db.delete(_table);
  }

  // ───────────────────────── Proveedores ─────────────────────────

  Future<int> insertSupplier(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert(_supplierTable, row);
  }

  Future<int> updateSupplier(int id, Map<String, dynamic> row) async {
    final db = await database;
    return await db.update(
      _supplierTable,
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> querySuppliers() async {
    final db = await database;
    return await db.query(_supplierTable, orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> queryPendingSuppliers() async {
    final db = await database;
    return await db.query(
      _supplierTable,
      where: 'is_synced = ?',
      whereArgs: [0],
    );
  }

  Future<int> updateSupplierSynced(int id, int serverId) async {
    final db = await database;
    return await db.update(
      _supplierTable,
      {'is_synced': 1, 'server_id': serverId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateSupplierSyncedOnly(int id) async {
    final db = await database;
    return await db.update(
      _supplierTable,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteSupplier(int id) async {
    final db = await database;
    return await db.delete(
      _supplierTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
