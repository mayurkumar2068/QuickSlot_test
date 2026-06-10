import '../entities/models.dart';

abstract class BookingRepository {
  Future<Booking> bookSlot({
    required int venueId,
    required int slotId,
    required DateTime date,
  });

  Future<List<Booking>> getUserBookings({required int userId});

  Future<void> cancelBooking({required int bookingId});

  Future<List<SlotStatus>> getSlots({
    required int venueId,
    required DateTime date,
  });
}
