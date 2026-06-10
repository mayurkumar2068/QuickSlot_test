import '../../domain/entities/models.dart';
import '../../domain/repositories/booking_repository.dart';
import '../quickslot_api.dart';

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._api);

  final QuickSlotApi _api;

  @override
  Future<Booking> bookSlot({
    required int venueId,
    required int slotId,
    required DateTime date,
  }) {
    return _api.bookSlot(venueId: venueId, slotId: slotId, date: date);
  }

  @override
  Future<List<Booking>> getUserBookings({required int userId}) {
    return _api.getUserBookings(userId: userId);
  }

  @override
  Future<void> cancelBooking({required int bookingId}) {
    return _api.cancelBooking(bookingId: bookingId);
  }

  @override
  Future<List<SlotStatus>> getSlots({
    required int venueId,
    required DateTime date,
  }) {
    return _api.getSlots(venueId: venueId, date: date);
  }
}
