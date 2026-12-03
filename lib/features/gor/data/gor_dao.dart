import 'package:sqflite/sqflite.dart';

import '../domain/gor_entity.dart';

class GorDao {
  const GorDao(this.database);

  final Database database;

  Future<List<GorEntity>> getGors({
    String query = '',
    String? category,
    String sort = 'newest',
  }) async {
    final conditions = <String>[];
    final arguments = <Object?>[];
    if (query.trim().isNotEmpty) {
      conditions.add('(name LIKE ? OR address LIKE ?)');
      arguments
        ..add('%${query.trim()}%')
        ..add('%${query.trim()}%');
    }
    if (category != null && category.isNotEmpty) {
      conditions.add('sport_category = ?');
      arguments.add(category);
    }

    final orderBy = switch (sort) {
      'price_low' => 'price_per_hour ASC',
      'price_high' => 'price_per_hour DESC',
      'name' => 'name ASC',
      _ => 'id ASC',
    };
    final rows = await database.query(
      'gors',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy: orderBy,
    );

    final result = <GorEntity>[];
    for (final row in rows) {
      result.add(await _hydrate(row));
    }
    return result;
  }

  Future<GorEntity?> getGor(int id) async {
    final rows = await database.query(
      'gors',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : _hydrate(rows.first);
  }

  Future<GorEntity> _hydrate(Map<String, Object?> row) async {
    final id = row['id']! as int;
    final images = await database.query(
      'gor_images',
      where: 'gor_id = ?',
      whereArgs: [id],
    );
    final facilities = await database.query(
      'gor_facilities',
      where: 'gor_id = ?',
      whereArgs: [id],
    );
    return GorEntity(
      id: id,
      name: row['name']! as String,
      sportCategory: row['sport_category']! as String,
      address: row['address']! as String,
      description: row['description']! as String,
      pricePerHour: row['price_per_hour']! as int,
      openHour: row['open_hour']! as int,
      closeHour: row['close_hour']! as int,
      rating: (row['rating']! as num).toDouble(),
      coverImageUrl: row['cover_image_url']! as String,
      images: images.map((item) => item['image_url']! as String).toList(),
      facilities: facilities.map((item) => item['name']! as String).toList(),
    );
  }

  Future<int> create({
    required Map<String, Object?> values,
    required List<String> images,
    required List<String> facilities,
  }) {
    return database.transaction((txn) async {
      final id = await txn.insert('gors', values);
      await _replaceGallery(txn, id, images);
      await _replaceFacilities(txn, id, facilities);
      return id;
    });
  }

  Future<void> update({
    required int id,
    required Map<String, Object?> values,
    required List<String> images,
    required List<String> facilities,
  }) {
    return database.transaction((txn) async {
      await txn.update('gors', values, where: 'id = ?', whereArgs: [id]);
      await _replaceGallery(txn, id, images);
      await _replaceFacilities(txn, id, facilities);
    });
  }

  Future<int> delete(int id) {
    return database.delete('gors', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> _replaceGallery(
    Transaction txn,
    int gorId,
    List<String> images,
  ) async {
    await txn.delete('gor_images', where: 'gor_id = ?', whereArgs: [gorId]);
    for (final url in images.where((item) => item.trim().isNotEmpty).toSet()) {
      await txn
          .insert('gor_images', {'gor_id': gorId, 'image_url': url.trim()});
    }
  }

  Future<void> _replaceFacilities(
    Transaction txn,
    int gorId,
    List<String> facilities,
  ) async {
    await txn.delete(
      'gor_facilities',
      where: 'gor_id = ?',
      whereArgs: [gorId],
    );
    for (final name
        in facilities.where((item) => item.trim().isNotEmpty).toSet()) {
      await txn.insert(
        'gor_facilities',
        {'gor_id': gorId, 'name': name.trim()},
      );
    }
  }
}
