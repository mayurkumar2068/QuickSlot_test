import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/models.dart';
import '../../state/providers.dart';
import '../widgets/common_widgets.dart';
import '../widgets/green_shell_header.dart';
import 'venue_detail_screen.dart';

class VenuesScreen extends ConsumerWidget {
  const VenuesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venuesAsync = ref.watch(venuesProvider);
    final user = ref.watch(authUserProvider)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GreenShellHeader(
          title: AppStrings.appName,
          subtitle: '${AppStrings.hiPrefix}, ${user.name}',
        ),
        Expanded(
          child: GreenShellBody(
            child: venuesAsync.when(
              data: (venues) {
                if (venues.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: EmptyState(
                      title: AppStrings.noVenuesTitle,
                      subtitle: AppStrings.noVenuesSubtitle,
                      icon: Icons.stadium_outlined,
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(venuesProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    itemCount: venues.length + 1,
                    separatorBuilder: (_, index) =>
                        SizedBox(height: index == 0 ? 14 : 12),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.venuesBrowseTitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              AppStrings.venuesBrowseSubtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        );
                      }
                      final venue = venues[index - 1];
                      return _VenueCard(venue: venue, index: index - 1);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(16),
                child: ErrorState(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(venuesProvider),
                ),
              ),
            ),
          ),
        ),
      ],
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
  if (value.contains('basket')) {
    return Icons.sports_basketball_rounded;
  }
  return Icons.sports_rounded;
}

class _VenueCard extends StatelessWidget {
  const _VenueCard({required this.venue, required this.index});

  final Venue venue;
  final int index;

  static const _ratings = ['4.8', '4.6', '4.9'];
  static const _distances = ['2.1 km', '3.4 km', '1.8 km'];

  @override
  Widget build(BuildContext context) {
    final rating = _ratings[index % _ratings.length];
    final distance = _distances[index % _distances.length];

    return Material(
      color: const Color(0xFFF7FAF8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => VenueDetailScreen(venue: venue),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE8F6EC), Color(0xFFC8EBD4)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _sportIcon(venue.sport),
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          rating,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text('•', style: TextStyle(color: AppColors.textMuted)),
                        const SizedBox(width: 4),
                        Text(
                          distance,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      venue.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _pill(venue.sport),
                        const SizedBox(width: 6),
                        _pill('₹${venue.pricePerHour.toStringAsFixed(0)}/hr'),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F8F2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
