import 'package:flutter_test/flutter_test.dart';
import 'package:gor_booking/features/favorite/data/favorite_dao.dart';
import 'package:gor_booking/features/gor/data/gor_dao.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('GOR CRUD and favorite toggle work through DAO', () async {
    final db = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE gors(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            sport_category TEXT NOT NULL,
            address TEXT NOT NULL,
            description TEXT NOT NULL,
            price_per_hour INTEGER NOT NULL,
            open_hour INTEGER NOT NULL,
            close_hour INTEGER NOT NULL,
            rating REAL NOT NULL,
            cover_image_url TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await database.execute('''
          CREATE TABLE gor_images(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            gor_id INTEGER NOT NULL,
            image_url TEXT NOT NULL
          )
        ''');
        await database.execute('''
          CREATE TABLE gor_facilities(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            gor_id INTEGER NOT NULL,
            name TEXT NOT NULL
          )
        ''');
        await database.execute('''
          CREATE TABLE favorites(
            user_id INTEGER NOT NULL,
            gor_id INTEGER NOT NULL,
            PRIMARY KEY(user_id, gor_id)
          )
        ''');
      },
    );

    final gorDao = GorDao(db);
    final favoriteDao = FavoriteDao(db);
    final values = {
      'name': 'GOR Test',
      'sport_category': 'Futsal',
      'address': 'Karawang',
      'description': 'Deskripsi GOR test',
      'price_per_hour': 90000,
      'open_hour': 8,
      'close_hour': 22,
      'rating': 4.7,
      'cover_image_url': 'https://example.com/cover.jpg',
      'created_at': DateTime.now().toIso8601String(),
    };

    final gorId = await gorDao.create(
      values: values,
      images: const ['https://example.com/cover.jpg'],
      facilities: const ['Parkir', 'Toilet'],
    );
    var gor = await gorDao.getGor(gorId);
    expect(gor, isNotNull);
    expect(gor!.name, 'GOR Test');
    expect(gor.facilities, containsAll(['Parkir', 'Toilet']));

    await gorDao.update(
      id: gorId,
      values: {...values, 'name': 'GOR Test Edit', 'price_per_hour': 95000},
      images: const ['https://example.com/new.jpg'],
      facilities: const ['Parkir', 'Musala'],
    );
    gor = await gorDao.getGor(gorId);
    expect(gor!.name, 'GOR Test Edit');
    expect(gor.pricePerHour, 95000);
    expect(gor.facilities, containsAll(['Parkir', 'Musala']));

    await favoriteDao.add(1, gorId);
    expect(await favoriteDao.isFavorite(1, gorId), isTrue);
    expect(await favoriteDao.getFavoriteIds(1), contains(gorId));
    await favoriteDao.remove(1, gorId);
    expect(await favoriteDao.isFavorite(1, gorId), isFalse);

    await gorDao.delete(gorId);
    expect(await gorDao.getGor(gorId), isNull);
    await db.close();
  });
}
