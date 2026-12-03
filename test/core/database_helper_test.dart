import 'package:flutter_test/flutter_test.dart';
import 'package:gor_booking/core/database/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('creates all core tables and seeds initial data', () async {
    await DatabaseHelper.instance.deleteDatabaseFile();
    final db = await DatabaseHelper.instance.database;

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    final tableNames = tables.map((row) => row['name']).toSet();

    expect(
        tableNames,
        containsAll({
          'users',
          'gors',
          'gor_images',
          'gor_facilities',
          'bookings',
          'favorites',
        }));

    expect((await db.query('gors')).length, greaterThanOrEqualTo(8));
    expect((await db.query('users')).length, greaterThanOrEqualTo(2));
    expect((await db.query('gor_images')).length, greaterThanOrEqualTo(8));
    expect((await db.query('gor_facilities')).length, greaterThanOrEqualTo(32));

    await DatabaseHelper.instance.close();
  });
}
