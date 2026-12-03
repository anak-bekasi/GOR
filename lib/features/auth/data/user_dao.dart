import 'package:sqflite/sqflite.dart';

import '../domain/auth_user.dart';

class UserDao {
  const UserDao(this._database);

  final Database _database;

  Future<Map<String, Object?>?> findByEmail(String email) async {
    final rows = await _database.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> findById(int id) async {
    final rows = await _database.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> insert({
    required String name,
    required String email,
    required String phone,
    required String passwordHash,
    required String salt,
    required String role,
  }) {
    return _database.insert('users', {
      'name': name,
      'email': email,
      'phone': phone,
      'password_hash': passwordHash,
      'salt': salt,
      'role': role,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<int> updateProfile({
    required int id,
    required String name,
    required String email,
    required String phone,
  }) {
    return _database.update(
      'users',
      {'name': name, 'email': email, 'phone': phone},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updatePassword({
    required int id,
    required String passwordHash,
    required String salt,
  }) {
    return _database.update(
      'users',
      {'password_hash': passwordHash, 'salt': salt},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) {
    return _database.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  static AuthUser toAuthUser(Map<String, Object?> row) {
    return AuthUser(
      id: row['id']! as int,
      name: row['name']! as String,
      email: row['email']! as String,
      phone: row['phone']! as String,
      role: row['role']! as String,
      avatarPath: row['avatar_path'] as String?,
    );
  }
}
