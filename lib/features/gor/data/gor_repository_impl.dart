import '../../../core/database/database_helper.dart';
import '../domain/gor_entity.dart';
import '../domain/gor_repository.dart';
import 'gor_dao.dart';

class GorRepositoryImpl implements GorRepository {
  const GorRepositoryImpl(this.databaseHelper);

  final DatabaseHelper databaseHelper;

  Future<GorDao> get _dao async => GorDao(await databaseHelper.database);

  @override
  Future<List<GorEntity>> getGors({
    String query = '',
    String? category,
    String sort = 'newest',
  }) async {
    return (await _dao).getGors(
      query: query,
      category: category,
      sort: sort,
    );
  }

  @override
  Future<GorEntity?> getGor(int id) async {
    return (await _dao).getGor(id);
  }

  Map<String, Object?> _values({
    required String name,
    required String sportCategory,
    required String address,
    required String description,
    required int pricePerHour,
    required int openHour,
    required int closeHour,
    required double rating,
    required String coverImageUrl,
  }) {
    return {
      'name': name,
      'sport_category': sportCategory,
      'address': address,
      'description': description,
      'price_per_hour': pricePerHour,
      'open_hour': openHour,
      'close_hour': closeHour,
      'rating': rating,
      'cover_image_url': coverImageUrl,
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  @override
  Future<int> createGor({
    required String name,
    required String sportCategory,
    required String address,
    required String description,
    required int pricePerHour,
    required int openHour,
    required int closeHour,
    required double rating,
    required String coverImageUrl,
    required List<String> images,
    required List<String> facilities,
  }) async {
    return (await _dao).create(
      values: _values(
        name: name,
        sportCategory: sportCategory,
        address: address,
        description: description,
        pricePerHour: pricePerHour,
        openHour: openHour,
        closeHour: closeHour,
        rating: rating,
        coverImageUrl: coverImageUrl,
      ),
      images: images,
      facilities: facilities,
    );
  }

  @override
  Future<void> updateGor({
    required int id,
    required String name,
    required String sportCategory,
    required String address,
    required String description,
    required int pricePerHour,
    required int openHour,
    required int closeHour,
    required double rating,
    required String coverImageUrl,
    required List<String> images,
    required List<String> facilities,
  }) async {
    final values = _values(
      name: name,
      sportCategory: sportCategory,
      address: address,
      description: description,
      pricePerHour: pricePerHour,
      openHour: openHour,
      closeHour: closeHour,
      rating: rating,
      coverImageUrl: coverImageUrl,
    );
    values.remove('created_at');
    await (await _dao).update(
      id: id,
      values: values,
      images: images,
      facilities: facilities,
    );
  }

  @override
  Future<void> deleteGor(int id) async {
    await (await _dao).delete(id);
  }
}
