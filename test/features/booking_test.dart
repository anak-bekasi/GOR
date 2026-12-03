import 'package:flutter_test/flutter_test.dart';
import 'package:gor_booking/features/booking/data/booking_dao.dart';
import 'package:gor_booking/features/booking/domain/booking_exception.dart';
import 'package:gor_booking/features/booking/domain/booking_rules.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('booking overlap and total calculations are correct', () {
    expect(
      BookingRules.overlaps(
        existingStart: 8,
        existingDuration: 2,
        requestedStart: 9,
        requestedDuration: 2,
      ),
      isTrue,
    );
    expect(
      BookingRules.overlaps(
        existingStart: 8,
        existingDuration: 2,
        requestedStart: 10,
        requestedDuration: 2,
      ),
      isFalse,
    );
    expect(
      BookingRules.calculateTotal(
        pricePerHour: 85000,
        durationHours: 3,
      ),
      255000,
    );
  });

  test('DAO rejects overlapping booking and supports cancel/delete', () async {
    final db = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE gors(
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL
          )
        ''');
        await database.execute('''
          CREATE TABLE bookings(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            gor_id INTEGER NOT NULL,
            booking_date TEXT NOT NULL,
            start_hour INTEGER NOT NULL,
            duration_hours INTEGER NOT NULL,
            total_price INTEGER NOT NULL,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await database.insert('gors', {'id': 1, 'name': 'GOR Test'});
      },
    );
    final dao = BookingDao(db);
    final date = DateTime(2030, 1, 10);

    await dao.create(
      userId: 1,
      gorId: 1,
      date: date,
      startHour: 8,
      durationHours: 2,
      totalPrice: 200000,
    );
    await expectLater(
      dao.create(
        userId: 1,
        gorId: 1,
        date: date,
        startHour: 9,
        durationHours: 2,
        totalPrice: 200000,
      ),
      throwsA(isA<BookingException>()),
    );

    final bookings = await dao.getByUser(1);
    expect(bookings, hasLength(1));
    await dao.cancel(bookings.first.id);
    final cancelled = await dao.getByUser(1);
    expect(cancelled.first.status, 'cancelled');
    await dao.delete(cancelled.first.id);
    expect(await dao.getByUser(1), isEmpty);
    await db.close();
  });
}
