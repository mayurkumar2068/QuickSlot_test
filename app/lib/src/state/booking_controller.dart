import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/models.dart';
import '../domain/repositories/booking_repository.dart';
import 'booking_providers.dart';
import 'repository_providers.dart';

class BookingController {
  BookingController(this._ref);

  final Ref _ref;

  BookingRepository get _repository => _ref.read(bookingRepositoryProvider);

  Future<Booking> confirmBooking({
    required int venueId,
    required int slotId,
    required DateTime date,
  }) {
    return _repository.bookSlot(
      venueId: venueId,
      slotId: slotId,
      date: date,
    );
  }

  Future<void> cancelBooking({required Booking booking}) async {
    await _repository.cancelBooking(bookingId: booking.id);
    await _ref.read(cancelledBookingsProvider.notifier).addCancelled(booking);
  }

  void refreshAfterBooking({required SlotQuery query}) {
    _ref.invalidate(slotsProvider(query));
    _ref.invalidate(bookingsProvider);
  }

  void refreshAfterCancel() {
    _ref.invalidate(bookingsProvider);
    _ref.invalidate(slotsProvider);
  }
}

final bookingControllerProvider = Provider<BookingController>((ref) {
  return BookingController(ref);
});
