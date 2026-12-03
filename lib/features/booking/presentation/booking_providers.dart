import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_helper.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/booking_repository.dart';
import '../domain/booking_entity.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(DatabaseHelper.instance);
});

final bookingHistoryProvider =
    FutureProvider.autoDispose<List<BookingEntity>>((ref) async {
  final user = ref.watch(authControllerProvider).asData?.value;
  if (user == null) return [];
  return ref.watch(bookingRepositoryProvider).getByUser(user.id);
});

final occupiedSlotsProvider =
    FutureProvider.autoDispose.family<List<BookingEntity>, OccupiedSlotFilter>(
  (ref, filter) async {
    return ref.watch(bookingRepositoryProvider).getOccupiedSlots(
          gorId: filter.gorId,
          date: filter.date,
        );
  },
);

class OccupiedSlotFilter {
  const OccupiedSlotFilter(this.gorId, this.date);
  final int gorId;
  final DateTime date;

  @override
  bool operator ==(Object other) =>
      other is OccupiedSlotFilter &&
      gorId == other.gorId &&
      date.year == other.date.year &&
      date.month == other.date.month &&
      date.day == other.date.day;

  @override
  int get hashCode => Object.hash(gorId, date.year, date.month, date.day);
}
