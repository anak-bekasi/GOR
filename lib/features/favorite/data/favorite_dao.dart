import 'package:sqflite/sqflite.dart';

class FavoriteDao {
  const FavoriteDao(this.database);

  final Database database;

  Future<Set<int>> getFavoriteIds(int userId) async {
    final rows = await database.query(
      'favorites',
      columns: ['gor_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map((row) => row['gor_id']! as int).toSet();
  }

  Future<bool> isFavorite(int userId, int gorId) async {
    final rows = await database.query(
      'favorites',
      where: 'user_id = ? AND gor_id = ?',
      whereArgs: [userId, gorId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> add(int userId, int gorId) async {
    await database.insert(
      'favorites',
      {'user_id': userId, 'gor_id': gorId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> remove(int userId, int gorId) {
    return database.delete(
      'favorites',
      where: 'user_id = ? AND gor_id = ?',
      whereArgs: [userId, gorId],
    );
  }
}
