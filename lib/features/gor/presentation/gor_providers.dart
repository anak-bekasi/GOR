import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_helper.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../favorite/data/favorite_repository.dart';
import '../data/gor_repository_impl.dart';
import '../domain/gor_entity.dart';
import '../domain/gor_repository.dart';

final gorRepositoryProvider = Provider<GorRepository>((ref) {
  return GorRepositoryImpl(DatabaseHelper.instance);
});

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  return FavoriteRepository(DatabaseHelper.instance);
});

final gorListProvider =
    FutureProvider.autoDispose.family<List<GorEntity>, GorFilter>(
  (ref, filter) async {
    return ref.watch(gorRepositoryProvider).getGors(
          query: filter.query,
          category: filter.category,
          sort: filter.sort,
        );
  },
);

final favoriteIdsProvider = FutureProvider.autoDispose<Set<int>>((ref) async {
  final user = ref.watch(authControllerProvider).asData?.value;
  if (user == null) return {};
  return ref.watch(favoriteRepositoryProvider).getFavoriteIds(user.id);
});

class GorFilter {
  const GorFilter({
    this.query = '',
    this.category,
    this.sort = 'newest',
  });

  final String query;
  final String? category;
  final String sort;

  @override
  bool operator ==(Object other) =>
      other is GorFilter &&
      query == other.query &&
      category == other.category &&
      sort == other.sort;

  @override
  int get hashCode => Object.hash(query, category, sort);
}

final gorDetailProvider =
    FutureProvider.autoDispose.family<GorEntity?, int>((ref, id) async {
  return ref.watch(gorRepositoryProvider).getGor(id);
});
