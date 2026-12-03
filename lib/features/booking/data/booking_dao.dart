import 'package:sqflite/sqflite.dart';

import '../domain/booking_entity.dart';
import '../domain/booking_exception.dart';

class BookingDao {
  const BookingDao(this.database);

  final Database database;

  String _date(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<List<Map<String, Object?>>?> conflictingBookings({
    required int gorId,
    required DateTime date,
    required int startHour,
    required int durationHours,
    int? excludeBookingId,
  }) async {
    final endHour = startHour + durationHours;
    final rows = await database.rawQuery(
      '''
      SELECT b.*
      FROM bookings b
      WHERE b.gor_id = ?
        AND b.booking_date = ?
        AND b.status = 'active'
        AND b.start_hour < ?
        AND (b.start_hour + b.duration_hours) > ?
        ${excludeBookingId == null ? '' : 'AND b.id != ?'}
      LIMIT 1
      ''',
      [
        gorId,
        _date(date),
        endHour,
        startHour,
        if (excludeBookingId != null) excludeBookingId,
      ],
    );
    return rows;
  }

  Future<int> create({
    required int userId,
    required int gorId,
    required DateTime date,
    required int startHour,
    required int durationHours,
    required int totalPrice,
  }) {
    return database.transaction((txn) async {
      final conflict = await txn.rawQuery(
        '''
        SELECT id FROM bookings
        WHERE gor_id = ?
          AND booking_date = ?
          AND status = 'active'
          AND start_hour < ?
          AND (start_hour + duration_hours) > ?
        LIMIT 1
        ''',
        [
          gorId,
          _date(date),
          startHour + durationHours,
          startHour,
        ],
      );
      if (conflict.isNotEmpty) {
        throw const BookingException(
          'Slot waktu bentrok dengan booking lain',
        );
      }
      return txn.insert('bookings', {
        'user_id': userId,
        'gor_id': gorId,
        'booking_date': _date(date),
        'start_hour': startHour,
        'duration_hours': durationHours,
        'total_price': totalPrice,
        'status': 'active',
        'created_at': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<void> reschedule({
    required int bookingId,
    required int gorId,
    required DateTime date,
    required int startHour,
    required int durationHours,
    required int totalPrice,
  }) {
    return database.transaction((txn) async {
      final conflict = await txn.rawQuery(
        '''
        SELECT id FROM bookings
        WHERE gor_id = ?
          AND booking_date = ?
          AND status = 'active'
          AND id != ?
          AND start_hour < ?
          AND (start_hour + duration_hours) > ?
        LIMIT 1
        ''',
        [
          gorId,
          _date(date),
          bookingId,
          startHour + durationHours,
          startHour,
        ],
      );
      if (conflict.isNotEmpty) {
        throw const BookingException(
          'Slot waktu bentrok dengan booking lain',
        );
      }
      await txn.update(
        'bookings',
        {
          'booking_date': _date(date),
          'start_hour': startHour,
          'duration_hours': durationHours,
          'total_price': totalPrice,
        },
        where: 'id = ?',
        whereArgs: [bookingId],
      );
    });
  }

  Future<List<BookingEntity>> getByUser(int userId) async {
    final rows = await database.rawQuery(
      '''
      SELECT b.*, g.name AS gor_name
      FROM bookings b
      JOIN gors g ON g.id = b.gor_id
      WHERE b.user_id = ?
      ORDER BY b.booking_date DESC, b.start_hour DESC
      ''',
      [userId],
    );
    return rows.map(_toEntity).toList();
  }

  Future<List<BookingEntity>> getOccupiedSlots({
    required int gorId,
    required DateTime date,
  }) async {
    final rows = await database.rawQuery(
      '''
      SELECT b.*, g.name AS gor_name
      FROM bookings b
      JOIN gors g ON g.id = b.gor_id
      WHERE b.gor_id = ? AND b.booking_date = ? AND b.status = 'active'
      ''',
      [gorId, _date(date)],
    );
    return rows.map(_toEntity).toList();
  }

  Future<void> cancel(int bookingId) {
    return database.update(
      'bookings',
      {'status': 'cancelled'},
      where: 'id = ?',
      whereArgs: [bookingId],
    );
  }

  Future<void> delete(int bookingId) {
    return database.delete(
      'bookings',
      where: 'id = ?',
      whereArgs: [bookingId],
    );
  }

  BookingEntity _toEntity(Map<String, Object?> row) {
    final date = DateTime.parse(row['booking_date']! as String);
    return BookingEntity(
      id: row['id']! as int,
      userId: row['user_id']! as int,
      gorId: row['gor_id']! as int,
      gorName: row['gor_name']! as String,
      bookingDate: date,
      startHour: row['start_hour']! as int,
      durationHours: row['duration_hours']! as int,
      totalPrice: row['total_price']! as int,
      status: row['status']! as String,
    );
  }
}
