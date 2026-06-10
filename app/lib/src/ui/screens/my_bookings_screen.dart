import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dialogs.dart';
import '../../domain/entities/models.dart';
import '../../domain/exceptions/api_exception.dart';
import '../../domain/services/booking_filter_service.dart';
import '../../state/providers.dart';
import '../widgets/common_widgets.dart';
import '../widgets/green_shell_header.dart';

class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen> {
  int _tabIndex = 0;

  String get _emptyTitle => switch (_tabIndex) {
    0 => AppStrings.bookingsUpcomingEmpty,
    1 => AppStrings.bookingsCompletedEmpty,
    _ => AppStrings.bookingsCancelledEmpty,
  };

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(bookingsProvider);
    final cancelledBookings = ref.watch(cancelledBookingsProvider);
    final venuesAsync = ref.watch(venuesProvider);
    final user = ref.watch(authUserProvider);

    if (user == null) {
      return const EmptyState(
        title: AppStrings.noUserTitle,
        subtitle: AppStrings.noUserSubtitle,
      );
    }

    final venueById = {
      for (final venue in venuesAsync.valueOrNull ?? <Venue>[]) venue.id: venue,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GreenShellHeader(
          title: AppStrings.bookingsTab,
          subtitle: '${AppStrings.hiPrefix}, ${user.name}',
          watermarkIcon: Icons.event_note_rounded,
        ),
        Expanded(
          child: GreenShellBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BookingsTabBar(
                  selectedIndex: _tabIndex,
                  onChanged: (index) => setState(() => _tabIndex = index),
                ),
                Expanded(
                  child: _tabIndex == 2
                      ? _buildCancelledList(cancelledBookings, venueById)
                      : bookingsAsync.when(
                          data: (bookings) {
                            final filtered = _tabIndex == 0
                                ? BookingFilterService.upcoming(bookings)
                                : BookingFilterService.completed(bookings);
                            return _buildBookingList(
                              bookings: filtered,
                              venueById: venueById,
                              hasAnyBookings: bookings.isNotEmpty,
                            );
                          },
                          loading: () => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          error: (error, _) => ErrorState(
                            message: error.toString(),
                            onRetry: () => ref.invalidate(bookingsProvider),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCancelledList(
    List<Booking> cancelledBookings,
    Map<int, Venue> venueById,
  ) {
    if (cancelledBookings.isEmpty) {
      return const EmptyState(
        title: AppStrings.bookingsCancelledEmpty,
        subtitle: 'Cancelled bookings will appear here.',
        icon: Icons.event_busy_outlined,
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(bookingsProvider);
        ref.invalidate(venuesProvider);
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: cancelledBookings.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final booking = cancelledBookings[index];
          return _BookingImageCard(
            booking: booking,
            venue: venueById[booking.venueId],
            badgeLabel: AppStrings.bookingCancelledBadge,
            badgeColor: const Color(0xFFE57373),
            showCancelAction: false,
          );
        },
      ),
    );
  }

  Widget _buildBookingList({
    required List<Booking> bookings,
    required Map<int, Venue> venueById,
    required bool hasAnyBookings,
  }) {
    if (bookings.isEmpty) {
      return EmptyState(
        title: hasAnyBookings ? _emptyTitle : AppStrings.bookingsEmptyTitle,
        subtitle: hasAnyBookings
            ? 'Switch tabs to see other bookings.'
            : AppStrings.bookingsEmptySubtitle,
        icon: Icons.bookmark_border,
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(bookingsProvider);
        ref.invalidate(venuesProvider);
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: bookings.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final booking = bookings[index];
          final venue = venueById[booking.venueId];

          if (_tabIndex == 0) {
            return _ConfirmedBookingCard(
              booking: booking,
              venue: venue,
              onCancelled: () => setState(() => _tabIndex = 2),
            );
          }
          return _CompletedBookingCard(booking: booking, venue: venue);
        },
      ),
    );
  }
}

class _BookingsTabBar extends StatelessWidget {
  const _BookingsTabBar({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  static const _tabs = [
    AppStrings.bookingsUpcomingTab,
    AppStrings.bookingsCompletedTab,
    AppStrings.bookingsCancelledTab,
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final selected = index == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: Column(
                children: [
                  Text(
                    _tabs[index],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

IconData _sportIcon(String sport) {
  final value = sport.toLowerCase();
  if (value.contains('badminton') || value.contains('tennis')) {
    return Icons.sports_tennis_rounded;
  }
  if (value.contains('football') || value.contains('soccer')) {
    return Icons.sports_soccer_rounded;
  }
  if (value.contains('cricket')) {
    return Icons.sports_cricket_rounded;
  }
  return Icons.sports_rounded;
}

class _BookingImageCard extends StatelessWidget {
  const _BookingImageCard({
    required this.booking,
    this.venue,
    required this.badgeLabel,
    required this.badgeColor,
    this.showCancelAction = true,
    this.onCancel,
    this.isCancelling = false,
  });

  final Booking booking;
  final Venue? venue;
  final String badgeLabel;
  final Color badgeColor;
  final bool showCancelAction;
  final VoidCallback? onCancel;
  final bool isCancelling;

  @override
  Widget build(BuildContext context) {
    final sport = venue?.sport ?? 'Sports';
    final location = venue?.location ?? 'Venue location';
    final price = venue?.pricePerHour ?? 0;

    return Material(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 148,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(AppAssets.bookingCardBg, fit: BoxFit.cover),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.45),
                        Colors.black.withValues(alpha: 0.1),
                        Colors.black.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_sportIcon(sport), color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        sport,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.venueName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white70,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('EEE, dd MMM yyyy').format(booking.bookingDate),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        booking.slotLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (price > 0)
                      Text(
                        '₹${price.toStringAsFixed(0)} ${AppStrings.bookingTotalLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      '${AppStrings.bookingIdLabel}: #${booking.id}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const Spacer(),
                    if (showCancelAction && onCancel != null)
                      OutlinedButton(
                        onPressed: isCancelling ? null : onCancel,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 34),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: isCancelling
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                AppStrings.cancelBookingCta,
                                style: TextStyle(fontSize: 12),
                              ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmedBookingCard extends ConsumerStatefulWidget {
  const _ConfirmedBookingCard({
    required this.booking,
    this.venue,
    required this.onCancelled,
  });

  final Booking booking;
  final Venue? venue;
  final VoidCallback onCancelled;

  @override
  ConsumerState<_ConfirmedBookingCard> createState() =>
      _ConfirmedBookingCardState();
}

class _ConfirmedBookingCardState extends ConsumerState<_ConfirmedBookingCard> {
  bool _isCancelling = false;

  @override
  Widget build(BuildContext context) {
    return _BookingImageCard(
      booking: widget.booking,
      venue: widget.venue,
      badgeLabel: AppStrings.bookingConfirmedBadge,
      badgeColor: AppColors.primary,
      isCancelling: _isCancelling,
      onCancel: _cancelBooking,
    );
  }

  Future<void> _cancelBooking() async {
    final confirmed = await AppDialogs.confirm(
      context: context,
      title: AppStrings.cancelBookingCta,
      description: 'Cancel booking at ${widget.booking.venueName}?',
      confirmText: AppStrings.cancelBookingCta,
    );
    if (!confirmed || !mounted) {
      return;
    }

    final bookingController = ref.read(bookingControllerProvider);
    setState(() => _isCancelling = true);
    try {
      await bookingController.cancelBooking(booking: widget.booking);
      if (!mounted) {
        return;
      }
      AppDialogs.showMessage(
        context: context,
        message: AppStrings.bookingCancelledMessage,
      );
      bookingController.refreshAfterCancel();
      widget.onCancelled();
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      AppDialogs.showMessage(
        context: context,
        message: error.message,
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isCancelling = false);
      }
    }
  }
}

class _CompletedBookingCard extends StatelessWidget {
  const _CompletedBookingCard({required this.booking, this.venue});

  final Booking booking;
  final Venue? venue;

  @override
  Widget build(BuildContext context) {
    final price = venue?.pricePerHour ?? 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.venueName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  AppStrings.bookingCompletedBadge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3B6FD9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            DateFormat('EEE, dd MMM yyyy').format(booking.bookingDate),
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            booking.slotLabel,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          if (price > 0) ...[
            const SizedBox(height: 6),
            Text(
              '₹${price.toStringAsFixed(0)} ${AppStrings.bookingTotalLabel}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
