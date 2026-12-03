import 'gor_entity.dart';

abstract interface class GorRepository {
  Future<List<GorEntity>> getGors({
    String query,
    String? category,
    String sort,
  });
  Future<GorEntity?> getGor(int id);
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
  });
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
  });
  Future<void> deleteGor(int id);
}
