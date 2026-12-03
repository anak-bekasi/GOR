import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../domain/auth_exception.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'password_hasher.dart';
import 'user_dao.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required DatabaseHelper databaseHelper,
    required SharedPreferences preferences,
  })  : _databaseHelper = databaseHelper,
        _preferences = preferences;

  static const _sessionUserIdKey = 'session_user_id';

  final DatabaseHelper _databaseHelper;
  final SharedPreferences _preferences;

  Future<UserDao> get _users async => UserDao(await _databaseHelper.database);

  @override
  Future<AuthUser?> getCurrentUser() async {
    final userId = _preferences.getInt(_sessionUserIdKey);
    if (userId == null) return null;

    final row = await (await _users).findById(userId);
    if (row == null) {
      await _preferences.remove(_sessionUserIdKey);
      return null;
    }
    return UserDao.toAuthUser(row);
  }

  @override
  Future<AuthUser> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final row = await (await _users).findByEmail(normalizedEmail);
    if (row == null ||
        PasswordHasher.hash(password, row['salt']! as String) !=
            row['password_hash']) {
      throw const AuthException('Email atau password salah');
    }

    await _preferences.setInt(_sessionUserIdKey, row['id']! as int);
    return UserDao.toAuthUser(row);
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _users;
    if (await users.findByEmail(normalizedEmail) != null) {
      throw const AuthException('Email sudah terdaftar');
    }

    final salt = PasswordHasher.createSalt();
    try {
      final id = await users.insert(
        name: name.trim(),
        email: normalizedEmail,
        phone: phone.trim(),
        passwordHash: PasswordHasher.hash(password, salt),
        salt: salt,
        role: 'user',
      );
      await _preferences.setInt(_sessionUserIdKey, id);

      final row = await users.findById(id);
      if (row == null) {
        throw const AuthException('Akun berhasil dibuat tetapi gagal dibaca');
      }
      return UserDao.toAuthUser(row);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const AuthException('Email sudah terdaftar');
      }
      rethrow;
    }
  }

  @override
  Future<AuthUser> updateProfile({
    required int userId,
    required String name,
    required String email,
    required String phone,
  }) async {
    final users = await _users;
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await users.findByEmail(normalizedEmail);
    if (existing != null && existing['id'] != userId) {
      throw const AuthException('Email sudah digunakan akun lain');
    }

    await users.updateProfile(
      id: userId,
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
    );
    final updated = await users.findById(userId);
    if (updated == null) {
      throw const AuthException('Akun tidak ditemukan');
    }
    return UserDao.toAuthUser(updated);
  }

  @override
  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final users = await _users;
    final user = await users.findById(userId);
    if (user == null) throw const AuthException('Akun tidak ditemukan');
    if (PasswordHasher.hash(currentPassword, user['salt']! as String) !=
        user['password_hash']) {
      throw const AuthException('Password saat ini tidak sesuai');
    }

    final salt = PasswordHasher.createSalt();
    await users.updatePassword(
      id: userId,
      salt: salt,
      passwordHash: PasswordHasher.hash(newPassword, salt),
    );
  }

  @override
  Future<void> deleteAccount(int userId) async {
    await (await _users).delete(userId);
    await _preferences.remove(_sessionUserIdKey);
  }

  @override
  Future<void> logout() async {
    await _preferences.remove(_sessionUserIdKey);
  }
}
