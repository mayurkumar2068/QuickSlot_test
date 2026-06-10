import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_strings.dart';
import '../../data/models.dart';
import '../../data/quickslot_api.dart';
import '../../state/providers.dart';
import '../widgets/common_widgets.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(bookingsProvider);
    final user = ref.watch(authUserProvider);

    if (user == null) {
      return const EmptyState(
        title: AppStrings.noUserTitle,
        subtitle: AppStrings.noUserSubtitle,
      );
    }

    return bookingsAsync.when(
      data: (bookings) {
        if (bookings.isEmpty) {
          return const EmptyState(
            title: AppStrings.bookingsEmptyTitle,
            subtitle: AppStrings.bookingsEmptySubtitle,
            icon: Icons.bookmark_border,
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(bookingsProvider),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _BookingCard(booking: bookings[index]);
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorState(
        message: error.toString(),
        onRetry: () => ref.invalidate(bookingsProvider),
      ),
    );
  }
}

class _BookingCard extends ConsumerStatefulWidget {
  const _BookingCard({required this.booking});

  final Booking booking;

  @override
  ConsumerState<_BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends ConsumerState<_BookingCard> {
  bool _isCancelling = false;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.booking.venueName,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            DateFormat('EEE, dd MMM yyyy').format(widget.booking.bookingDate),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
          ),
          const SizedBox(height: 2),
          Text(
            widget.booking.slotLabel,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: _isCancelling ? null : _cancelBooking,
              icon: _isCancelling
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.close),
              label: const Text(AppStrings.cancelBookingCta),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelBooking() async {
    final user = ref.read(authUserProvider);
    if (user == null) {
      return;
    }

    setState(() => _isCancelling = true);
    try {
      await ref
          .read(quickSlotApiProvider)
          .cancelBooking(bookingId: widget.booking.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.bookingCancelledMessage),
          behavior: SnackBarBehavior.floating,
        ),
      );
      ref.invalidate(bookingsProvider);
      ref.invalidate(slotsProvider);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCancelling = false);
      }
    }
  }
}
