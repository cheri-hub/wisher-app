import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/wish.dart';

class WishRepository {
  static const String _tableName = 'wishes';
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'wisher.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT,
            deadline TEXT,
            intensity INTEGER NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<Wish>> getAllWishes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(_tableName);
    return List.generate(maps.length, (i) => Wish.fromMap(maps[i]));
  }

  Future<void> addWish(Wish wish) async {
    final db = await database;
    await db.insert(
      _tableName,
      wish.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateWish(Wish wish) async {
    final db = await database;
    await db.update(
      _tableName,
      wish.toMap(),
      where: 'id = ?',
      whereArgs: [wish.id],
    );
  }

  Future<void> deleteWish(String id) async {
    final db = await database;
    await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countHighIntensityWishes() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $_tableName WHERE intensity >= 8',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Wish>> getTopWishesByIntensity(int limit) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'intensity DESC, createdAt DESC',
      limit: limit,
    );
    return List.generate(maps.length, (i) => Wish.fromMap(maps[i]));
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
