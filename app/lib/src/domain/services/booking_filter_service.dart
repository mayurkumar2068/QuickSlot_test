import '../entities/models.dart';

class BookingFilterService {
  const BookingFilterService._();

  static DateTime _startOfToday() {
    final today = DateTime.now();
    return DateTime(today.year, today.month, today.day);
  }

  static List<Booking> upcoming(List<Booking> bookings) {
    final startOfToday = _startOfToday();
    return bookings
        .where((booking) => !booking.bookingDate.isBefore(startOfToday))
        .toList();
  }

  static List<Booking> completed(List<Booking> bookings) {
    final startOfToday = _startOfToday();
    return bookings
        .where((booking) => booking.bookingDate.isBefore(startOfToday))
        .toList();
  }
}
