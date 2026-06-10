import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dialogs.dart';
import '../../domain/entities/models.dart';
import '../../domain/exceptions/api_exception.dart';
import '../../domain/services/booking_error_mapper.dart';
import '../../state/providers.dart';
import '../widgets/common_widgets.dart';

class VenueDetailScreen extends ConsumerStatefulWidget {
  const VenueDetailScreen({super.key, required this.venue});

  final Venue venue;

  @override
  ConsumerState<VenueDetailScreen> createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends ConsumerState<VenueDetailScreen> {
  late DateTime _selectedDate;
  SlotStatus? _selectedSlot;
  int? _bookingSlotId;

  static const _ratings = ['4.8', '4.6', '4.9'];
  static const _distances = ['2.1 km', '3.4 km', '1.8 km'];
  static const _facilityItems = [
    (Icons.local_parking_outlined, 'Parking'),
    (Icons.shower_outlined, 'Shower'),
    (Icons.checkroom_outlined, 'Changing'),
    (Icons.water_drop_outlined, 'Water'),
    (Icons.sports_tennis_rounded, 'Equipment'),
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  List<DateTime> get _dateOptions {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    return List.generate(7, (index) => start.add(Duration(days: index)));
  }

  @override
  Widget build(BuildContext context) {
    final dateOnly = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final query = SlotQuery(venueId: widget.venue.id, date: dateOnly);
    final slotsAsync = ref.watch(slotsProvider(query));
    final rating = _ratings[widget.venue.id % _ratings.length];
    final distance = _distances[widget.venue.id % _distances.length];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: slotsAsync.when(
        data: (slots) => _buildContent(
          context: context,
          slots: slots,
          query: query,
          rating: rating,
          distance: distance,
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorState(
          message: error.toString(),
          onRetry: () => ref.invalidate(slotsProvider(query)),
        ),
      ),
      bottomNavigationBar: _selectedSlot == null
          ? null
          : _BottomBookingBar(
              venue: widget.venue,
              date: dateOnly,
              slot: _selectedSlot!,
              onContinue: () => _openReviewSheet(
                slot: _selectedSlot!,
                query: query,
              ),
            ),
    );
  }

  Widget _buildContent({
    required BuildContext context,
    required List<SlotStatus> slots,
    required SlotQuery query,
    required String rating,
    required String distance,
  }) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(slotsProvider(query)),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _GreenHeader(venue: widget.venue),
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.venue.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$rating (128 reviews)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                '•',
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                distance,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _tagChip('Indoor Court'),
                              _tagChip('${widget.venue.sport} Court'),
                              _tagChip('Air Conditioned'),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  AppStrings.chooseDateLabel,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: _pickDate,
                                icon: const Icon(
                                  Icons.calendar_month_rounded,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 82,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _dateOptions.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                final date = _dateOptions[index];
                                final isSelected = _isSameDay(
                                  date,
                                  _selectedDate,
                                );
                                final isToday = _isSameDay(
                                  date,
                                  DateTime.now(),
                                );
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedDate = date;
                                      _selectedSlot = null;
                                    });
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(
                                      milliseconds: 160,
                                    ),
                                    width: 58,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                          : const Color(0xFFF7FAF8),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.border,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          isToday
                                              ? 'Today'
                                              : DateFormat('EEE').format(date),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                                ? Colors.white
                                                : AppColors.textMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          DateFormat('d').format(date),
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: isSelected
                                                ? Colors.white
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          DateFormat('MMM').format(date),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isSelected
                                                ? Colors.white70
                                                : AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  AppStrings.availableSlotsLabel,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              _legendDot(
                                const Color(0xFFB8E6C8),
                                AppStrings.availableLabel,
                              ),
                              const SizedBox(width: 10),
                              _legendDot(
                                const Color(0xFFF8C4C4),
                                AppStrings.bookedLabel,
                              ),
                              const SizedBox(width: 10),
                              _legendDot(
                                AppColors.primary,
                                AppStrings.selectedLegend,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (slots.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: EmptyState(
                                title: AppStrings.slotEmptyTitle,
                                subtitle: AppStrings.slotEmptySubtitle,
                                icon: Icons.schedule,
                              ),
                            )
                          else
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: slots.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 1.45,
                              ),
                              itemBuilder: (context, index) {
                                final slot = slots[index];
                                final isSelected =
                                    _selectedSlot?.slotId == slot.slotId;
                                final isBooking =
                                    _bookingSlotId == slot.slotId;
                                return _SlotChip(
                                  slot: slot,
                                  isSelected: isSelected,
                                  isBooking: isBooking,
                                  onTap: slot.isAvailable && !isBooking
                                      ? () => setState(
                                          () => _selectedSlot = slot,
                                        )
                                      : null,
                                );
                              },
                            ),
                          const SizedBox(height: 18),
                          const Text(
                            AppStrings.facilitiesLabel,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: _facilityItems
                                .map(
                                  (item) => _FacilityItem(
                                    icon: item.$1,
                                    label: item.$2,
                                  ),
                                )
                                .toList(),
                          ),
                          SizedBox(
                            height: _selectedSlot == null ? 24 : 96,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tagChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F4),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year, now.month, now.day + 14),
    );
    if (selected == null) {
      return;
    }
    setState(() {
      _selectedDate = selected;
      _selectedSlot = null;
    });
  }

  Future<void> _openReviewSheet({
    required SlotStatus slot,
    required SlotQuery query,
  }) async {
    final user = ref.read(authUserProvider);
    if (user == null) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      AppStrings.reviewBookingTitle,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _ReviewVenueCard(venue: widget.venue),
              const SizedBox(height: 14),
              _reviewRow(
                Icons.calendar_today_outlined,
                'Date',
                DateFormat('dd MMM yyyy').format(query.date),
              ),
              _reviewRow(Icons.schedule_rounded, 'Time', slot.label),
              _reviewRow(
                Icons.sports_tennis_rounded,
                'Sport',
                widget.venue.sport,
              ),
              _reviewRow(Icons.person_outline_rounded, 'Player', user.name),
              _reviewRow(
                Icons.payments_outlined,
                'Total Price',
                '₹${widget.venue.pricePerHour.toStringAsFixed(0)}',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_offer_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        AppStrings.promoCodeLabel,
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    Text(
                      AppStrings.promoApplyCta,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                AppStrings.totalPayableLabel,
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              Text(
                '₹${widget.venue.pricePerHour.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: _bookingSlotId == null
                      ? () async {
                          Navigator.of(sheetContext).pop();
                          await _confirmAndBook(slot: slot, query: query);
                        }
                      : null,
                  icon: const Icon(Icons.lock_outline_rounded, size: 18),
                  label: const Text(AppStrings.bookingConfirmCta),
                ),
              ),
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    AppStrings.secureBookingNote,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _reviewRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndBook({
    required SlotStatus slot,
    required SlotQuery query,
  }) async {
    if (ref.read(authUserProvider) == null) {
      return;
    }

    final bookingController = ref.read(bookingControllerProvider);
    setState(() => _bookingSlotId = slot.slotId);
    try {
      await bookingController.confirmBooking(
        venueId: widget.venue.id,
        slotId: slot.slotId,
        date: query.date,
      );
      if (!mounted) {
        return;
      }
      await AppDialogs.showSuccess(
        context: context,
        title: AppStrings.bookingSuccessTitle,
        message: AppStrings.bookingSuccessTemplate.replaceFirst(
          '%s',
          slot.label,
        ),
      );
      if (!mounted) {
        return;
      }
      ref.read(selectedHomeTabProvider.notifier).state = 1;
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      AppDialogs.showMessage(
        context: context,
        message: BookingErrorMapper.messageFor(error),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _bookingSlotId = null;
          _selectedSlot = null;
        });
      }
      bookingController.refreshAfterBooking(query: query);
    }
  }
}

IconData _detailSportIcon(String sport) {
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
  if (value.contains('basket')) {
    return Icons.sports_basketball_rounded;
  }
  return Icons.sports_rounded;
}

class _GreenHeader extends StatelessWidget {
  const _GreenHeader({required this.venue});

  final Venue venue;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      height: 148 + topPadding,
      padding: EdgeInsets.only(top: topPadding),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF179C46),
            Color(0xFF2EAE57),
            Color(0xFF5EC687),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 20,
            bottom: 36,
            child: Icon(
              _detailSportIcon(venue.sport),
              size: 88,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          Positioned(
            top: 6,
            left: 8,
            child: _CircleIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
          Positioned(
            top: 6,
            right: 8,
            child: Row(
              children: [
                _CircleIconButton(
                  icon: Icons.favorite_border_rounded,
                  onTap: () {},
                ),
                const SizedBox(width: 8),
                _CircleIconButton(
                  icon: Icons.ios_share_rounded,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 18, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.slot,
    required this.isSelected,
    required this.isBooking,
    this.onTap,
  });

  final SlotStatus slot;
  final bool isSelected;
  final bool isBooking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final available = slot.isAvailable;
    Color background;
    Color textColor;
    Color borderColor;

    if (isSelected) {
      background = AppColors.primary;
      textColor = Colors.white;
      borderColor = AppColors.primary;
    } else if (!available) {
      background = const Color(0xFFFFF0F0);
      textColor = const Color(0xFFD84343);
      borderColor = const Color(0xFFF8C4C4);
    } else {
      background = const Color(0xFFEEF9F1);
      textColor = AppColors.primary;
      borderColor = const Color(0xFFB8E6C8);
    }

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Center(
          child: Text(
            _shortLabel(slot.label),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  String _shortLabel(String label) {
    final parts = label.split(' - ');
    if (parts.isEmpty) {
      return label;
    }
    return parts.first.trim();
  }
}

class _FacilityItem extends StatelessWidget {
  const _FacilityItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 22, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _ReviewVenueCard extends StatelessWidget {
  const _ReviewVenueCard({required this.venue});

  final Venue venue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE8F6EC), Color(0xFFC8EBD4)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _detailSportIcon(venue.sport),
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  venue.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${venue.sport} Court • ${venue.location}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBookingBar extends StatelessWidget {
  const _BottomBookingBar({
    required this.venue,
    required this.date,
    required this.slot,
    required this.onContinue,
  });

  final Venue venue;
  final DateTime date;
  final SlotStatus slot;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F6EC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _detailSportIcon(venue.sport),
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    AppStrings.slotSelectedLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${DateFormat('EEE, d MMM').format(date)} • ${slot.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '₹${venue.pricePerHour.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: onContinue,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppStrings.continueCta),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
