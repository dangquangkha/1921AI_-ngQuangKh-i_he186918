import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import 'user_repository.dart';

class SqliteUserRepository implements UserRepository {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'user_manager.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY,
            fullName TEXT NOT NULL,
            email TEXT NOT NULL,
            avatar TEXT NOT NULL
          )
        ''');

        // Populate sample data matching requirements
        await db.insert('users', {
          'id': 1,
          'fullName': 'Nguyễn Văn An',
          'email': 'an.nguyen@gmail.com',
          'avatar': 'assets/default_avatar.jpg',
        });
        await db.insert('users', {
          'id': 2,
          'fullName': 'Trần Thị Bình',
          'email': 'binh.tran@gmail.com',
          'avatar': 'assets/default_avatar.jpg',
        });
        await db.insert('users', {
          'id': 3,
          'fullName': 'Lê Minh Cường',
          'email': 'cuong.le@gmail.com',
          'avatar': 'assets/default_avatar.jpg',
        });
      },
    );
  }

  @override
  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users');
    return List.generate(maps.length, (i) {
      return UserModel.fromMap(maps[i]);
    });
  }

  @override
  Future<void> addUser(UserModel user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final db = await database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  @override
  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
