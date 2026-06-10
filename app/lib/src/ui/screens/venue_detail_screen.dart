import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/app_dialogs.dart';
import '../../data/models.dart';
import '../../data/quickslot_api.dart';
import '../../state/providers.dart';
import '../widgets/common_widgets.dart';

class VenueDetailScreen extends ConsumerStatefulWidget {
  const VenueDetailScreen({super.key, required this.venue});

  final Venue venue;

  @override
  ConsumerState<VenueDetailScreen> createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends ConsumerState<VenueDetailScreen> {
  DateTime _selectedDate = DateTime.now();
  int? _bookingSlotId;

  @override
  Widget build(BuildContext context) {
    final dateOnly = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final query = SlotQuery(venueId: widget.venue.id, date: dateOnly);
    final slotsAsync = ref.watch(slotsProvider(query));

    return Scaffold(
      appBar: AppBar(title: Text(widget.venue.name)),
      body: AiBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.venue.location,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _chip(context, widget.venue.sport),
                        _chip(
                          context,
                          'INR ${widget.venue.pricePerHour.toStringAsFixed(0)}/hr',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 180),
                        child: OutlinedButton(
                          onPressed: _pickDate,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_month_rounded),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('EEE, dd MMM').format(dateOnly),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: slotsAsync.when(
                data: (slots) {
                  if (slots.isEmpty) {
                    return const EmptyState(
                      title: AppStrings.slotEmptyTitle,
                      subtitle: AppStrings.slotEmptySubtitle,
                      icon: Icons.schedule,
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(slotsProvider(query)),
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: slots.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 1.8,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                      itemBuilder: (context, index) {
                        final slot = slots[index];
                        final isBooking = _bookingSlotId == slot.slotId;
                        return _SlotCard(
                          slot: slot,
                          isBooking: isBooking,
                          onTap: slot.isAvailable && !isBooking
                              ? () => _confirmAndBook(slot: slot, query: query)
                              : null,
                        );
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => ErrorState(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(slotsProvider(query)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
    setState(() => _selectedDate = selected);
  }

  Future<void> _confirmAndBook({
    required SlotStatus slot,
    required SlotQuery query,
  }) async {
    if (ref.read(authUserProvider) == null) {
      return;
    }

    final confirmed = await AppDialogs.confirm(
      context: context,
      title: AppStrings.bookingConfirmTitle,
      description:
          'Book ${widget.venue.name}\n${slot.label}\nfor ${DateFormat('dd MMM yyyy').format(query.date)}?',
      cancelText: AppStrings.bookingCancelCta,
      confirmText: AppStrings.bookingConfirmCta,
    );

    if (!confirmed || !mounted) {
      return;
    }

    setState(() => _bookingSlotId = slot.slotId);
    try {
      await ref
          .read(quickSlotApiProvider)
          .bookSlot(
            venueId: widget.venue.id,
            slotId: slot.slotId,
            date: query.date,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.bookingSuccessTemplate.replaceFirst('%s', slot.label),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      final conflictMessage = error.statusCode == 409
          ? AppStrings.bookingConflictMessage
          : error.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(conflictMessage),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _bookingSlotId = null);
      }
      ref.invalidate(slotsProvider(query));
      ref.invalidate(bookingsProvider);
    }
  }

  Widget _chip(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({required this.slot, required this.isBooking, this.onTap});

  final SlotStatus slot;
  final bool isBooking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final available = slot.isAvailable;
    final color = available ? const Color(0xFF2CFFAF) : const Color(0xFFFF4E70);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                slot.label,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isBooking
                        ? AppStrings.bookingInProgress
                        : (available
                              ? AppStrings.availableLabel
                              : AppStrings.bookedLabel),
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
