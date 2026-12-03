import 'package:equatable/equatable.dart';

class BookingEntity extends Equatable {
  const BookingEntity({
    required this.id,
    required this.userId,
    required this.gorId,
    required this.gorName,
    required this.bookingDate,
    required this.startHour,
    required this.durationHours,
    required this.totalPrice,
    required this.status,
  });

  final int id;
  final int userId;
  final int gorId;
  final String gorName;
  final DateTime bookingDate;
  final int startHour;
  final int durationHours;
  final int totalPrice;
  final String status;

  int get endHour => startHour + durationHours;

  bool get isUpcoming {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return status == 'active' && !bookingDate.isBefore(today);
  }

  bool get isCompleted {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return status == 'active' && bookingDate.isBefore(today);
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        gorId,
        gorName,
        bookingDate,
        startHour,
        durationHours,
        totalPrice,
        status,
      ];
}
