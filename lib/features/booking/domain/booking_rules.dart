abstract final class BookingRules {
  static bool overlaps({
    required int existingStart,
    required int existingDuration,
    required int requestedStart,
    required int requestedDuration,
  }) {
    final existingEnd = existingStart + existingDuration;
    final requestedEnd = requestedStart + requestedDuration;
    return existingStart < requestedEnd && requestedStart < existingEnd;
  }

  static int calculateTotal({
    required int pricePerHour,
    required int durationHours,
  }) {
    return pricePerHour * durationHours;
  }
}
