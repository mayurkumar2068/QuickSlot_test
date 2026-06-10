import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/storage_keys.dart';
import '../domain/entities/models.dart';
import '../domain/value_objects/slot_query.dart';
import 'app_providers.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

export '../domain/value_objects/slot_query.dart';

final selectedHomeTabProvider = StateProvider<int>((ref) => 0);

final venuesProvider = FutureProvider<List<Venue>>((ref) async {
  final repository = ref.watch(venueRepositoryProvider);
  return repository.getVenues();
});

final slotsProvider = FutureProvider.family<List<SlotStatus>, SlotQuery>((
  ref,
  query,
) async {
  final repository = ref.watch(bookingRepositoryProvider);
  return repository.getSlots(venueId: query.venueId, date: query.date);
});

final bookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final user = ref.watch(authUserProvider);
  if (user == null) {
    return <Booking>[];
  }
  final repository = ref.watch(bookingRepositoryProvider);
  return repository.getUserBookings(userId: user.id);
});

class CancelledBookingsNotifier extends StateNotifier<List<Booking>> {
  CancelledBookingsNotifier(this._prefs, this._userId) : super(const []) {
    _load();
  }

  final SharedPreferences _prefs;
  final int? _userId;

  String? get _storageKey {
    final userId = _userId;
    if (userId == null) {
      return null;
    }
    return '${StorageKeys.cancelledBookingsPrefix}$userId';
  }

  void _load() {
    final key = _storageKey;
    if (key == null) {
      state = const [];
      return;
    }
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      state = const [];
      return;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      state = decoded
          .map((item) => Booking.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      state = const [];
    }
  }

  Future<void> addCancelled(Booking booking) async {
    if (_userId == null) {
      return;
    }
    if (state.any((item) => item.id == booking.id)) {
      return;
    }
    state = [booking, ...state];
    await _persist();
  }

  Future<void> _persist() async {
    final key = _storageKey;
    if (key == null) {
      return;
    }
    final encoded = jsonEncode(state.map((booking) => booking.toJson()).toList());
    await _prefs.setString(key, encoded);
  }
}

final cancelledBookingsProvider =
    StateNotifierProvider<CancelledBookingsNotifier, List<Booking>>((ref) {
      final prefs = ref.watch(sharedPreferencesProvider);
      final userId = ref.watch(authUserProvider)?.id;
      return CancelledBookingsNotifier(prefs, userId);
    });
