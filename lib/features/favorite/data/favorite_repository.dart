import '../../../core/database/database_helper.dart';
import 'favorite_dao.dart';

class FavoriteRepository {
  const FavoriteRepository(this.databaseHelper);

  final DatabaseHelper databaseHelper;

  Future<FavoriteDao> get _dao async =>
      FavoriteDao(await databaseHelper.database);

  Future<Set<int>> getFavoriteIds(int userId) async =>
      (await _dao).getFavoriteIds(userId);

  Future<void> toggle({
    required int userId,
    required int gorId,
  }) async {
    final dao = await _dao;
    if (await dao.isFavorite(userId, gorId)) {
      await dao.remove(userId, gorId);
    } else {
      await dao.add(userId, gorId);
    }
  }
}
