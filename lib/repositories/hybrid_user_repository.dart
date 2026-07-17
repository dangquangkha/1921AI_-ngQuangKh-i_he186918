import 'package:flutter/foundation.dart';
import '../models/user.dart';
import 'user_repository.dart';
import 'sqlite_user_repository.dart';

class HybridUserRepository implements UserRepository {
  final List<UserModel> _inMemoryUsers = [
    const UserModel(
      id: 1,
      fullName: 'Nguyễn Văn An',
      email: 'an.nguyen@gmail.com',
      avatar: 'assets/default_avatar.jpg',
    ),
    const UserModel(
      id: 2,
      fullName: 'Trần Thị Bình',
      email: 'binh.tran@gmail.com',
      avatar: 'assets/default_avatar.jpg',
    ),
    const UserModel(
      id: 3,
      fullName: 'Lê Minh Cường',
      email: 'cuong.le@gmail.com',
      avatar: 'assets/default_avatar.jpg',
    ),
  ];
  final SqliteUserRepository _sqlite = SqliteUserRepository();
  bool _initialized = false;
  bool _useSqlite = true;

  Future<void> _init() async {
    if (_initialized) return;
    try {
      await _sqlite.database;
      _useSqlite = true;
    } catch (e) {
      debugPrint('SQLite initialization failed, falling back to InMemory: $e');
      _useSqlite = false;
    }
    _initialized = true;
  }

  @override
  Future<List<UserModel>> getUsers() async {
    await _init();
    if (_useSqlite) {
      try {
        final users = await _sqlite.getUsers();
        _inMemoryUsers.clear();
        _inMemoryUsers.addAll(users);
        return users;
      } catch (e) {
        debugPrint('SQLite getUsers failed: $e');
      }
    }
    return List<UserModel>.from(_inMemoryUsers);
  }

  @override
  Future<void> addUser(UserModel user) async {
    await _init();
    if (_useSqlite) {
      try {
        await _sqlite.addUser(user);
      } catch (e) {
        debugPrint('SQLite addUser failed: $e');
      }
    }
    _inMemoryUsers.removeWhere((u) => u.id == user.id);
    _inMemoryUsers.add(user);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _init();
    if (_useSqlite) {
      try {
        await _sqlite.updateUser(user);
      } catch (e) {
        debugPrint('SQLite updateUser failed: $e');
      }
    }
    final index = _inMemoryUsers.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _inMemoryUsers[index] = user;
    }
  }

  @override
  Future<void> deleteUser(int id) async {
    await _init();
    if (_useSqlite) {
      try {
        await _sqlite.deleteUser(id);
      } catch (e) {
        debugPrint('SQLite deleteUser failed: $e');
      }
    }
    _inMemoryUsers.removeWhere((u) => u.id == id);
  }
}
