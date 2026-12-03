import '../../../core/database/database_helper.dart';
import '../domain/booking_entity.dart';
import '../domain/booking_exception.dart';
import '../domain/booking_rules.dart';
import 'booking_dao.dart';

class BookingRepository {
  const BookingRepository(this.databaseHelper);

  final DatabaseHelper databaseHelper;

  Future<BookingDao> get _dao async =>
      BookingDao(await databaseHelper.database);

  Future<int> create({
    required int userId,
    required int gorId,
    required DateTime date,
    required int startHour,
    required int durationHours,
    required int pricePerHour,
  }) async {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    if (dateOnly.isBefore(todayOnly)) {
      throw const BookingException('Tanggal booking tidak boleh masa lalu');
    }
    if (durationHours < 1 || durationHours > 4) {
      throw const BookingException('Durasi booking harus 1-4 jam');
    }

    final dao = await _dao;
    final conflict = await dao.conflictingBookings(
      gorId: gorId,
      date: dateOnly,
      startHour: startHour,
      durationHours: durationHours,
    );
    if (conflict != null && conflict.isNotEmpty) {
      throw const BookingException('Slot waktu bentrok dengan booking lain');
    }
    final total = BookingRules.calculateTotal(
      pricePerHour: pricePerHour,
      durationHours: durationHours,
    );
    return dao.create(
      userId: userId,
      gorId: gorId,
      date: dateOnly,
      startHour: startHour,
      durationHours: durationHours,
      totalPrice: total,
    );
  }

  Future<void> reschedule({
    required int bookingId,
    required int gorId,
    required DateTime date,
    required int startHour,
    required int durationHours,
    required int pricePerHour,
  }) async {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    if (dateOnly.isBefore(todayOnly)) {
      throw const BookingException('Tanggal booking tidak boleh masa lalu');
    }
    if (durationHours < 1 || durationHours > 4) {
      throw const BookingException('Durasi booking harus 1-4 jam');
    }

    final dao = await _dao;
    final conflict = await dao.conflictingBookings(
      gorId: gorId,
      date: dateOnly,
      startHour: startHour,
      durationHours: durationHours,
      excludeBookingId: bookingId,
    );
    if (conflict != null && conflict.isNotEmpty) {
      throw const BookingException('Slot waktu bentrok dengan booking lain');
    }
    await dao.reschedule(
      bookingId: bookingId,
      gorId: gorId,
      date: dateOnly,
      startHour: startHour,
      durationHours: durationHours,
      totalPrice: BookingRules.calculateTotal(
        pricePerHour: pricePerHour,
        durationHours: durationHours,
      ),
    );
  }

  Future<List<BookingEntity>> getByUser(int userId) async =>
      (await _dao).getByUser(userId);

  Future<List<BookingEntity>> getOccupiedSlots({
    required int gorId,
    required DateTime date,
  }) async =>
      (await _dao).getOccupiedSlots(gorId: gorId, date: date);

  Future<void> cancel(int bookingId) async => (await _dao).cancel(bookingId);

  Future<void> delete(int bookingId) async => (await _dao).delete(bookingId);
}
