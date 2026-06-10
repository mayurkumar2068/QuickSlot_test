import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import 'app_providers.dart';
import 'auth_providers.dart';

final selectedHomeTabProvider = StateProvider<int>((ref) => 0);

final venuesProvider = FutureProvider<List<Venue>>((ref) async {
  final api = ref.watch(quickSlotApiProvider);
  return api.getVenues();
});

class SlotQuery {
  const SlotQuery({required this.venueId, required this.date});

  final int venueId;
  final DateTime date;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SlotQuery &&
          runtimeType == other.runtimeType &&
          venueId == other.venueId &&
          date.year == other.date.year &&
          date.month == other.date.month &&
          date.day == other.date.day;

  @override
  int get hashCode => Object.hash(venueId, date.year, date.month, date.day);
}

final slotsProvider = FutureProvider.family<List<SlotStatus>, SlotQuery>((
  ref,
  query,
) async {
  final api = ref.watch(quickSlotApiProvider);
  return api.getSlots(venueId: query.venueId, date: query.date);
});

final bookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final user = ref.watch(authUserProvider);
  if (user == null) {
    return <Booking>[];
  }
  final api = ref.watch(quickSlotApiProvider);
  return api.getUserBookings(userId: user.id);
});
