import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../state/providers.dart';
import '../widgets/app_bottom_nav.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';
import 'venues_screen.dart';

class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({super.key});

  static const _tabs = [
    AppBottomNavItem(
      icon: Icons.stadium_outlined,
      selectedIcon: Icons.stadium_rounded,
      label: AppStrings.venuesTab,
    ),
    AppBottomNavItem(
      icon: Icons.event_note_outlined,
      selectedIcon: Icons.event_note_rounded,
      label: AppStrings.bookingsNavLabel,
    ),
    AppBottomNavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: AppStrings.profileTab,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedHomeTabProvider);

    return Scaffold(
      backgroundColor: _tabBackground(selectedTab),
      extendBody: true,
      body: Container(
        color: _tabBackground(selectedTab),
        child: IndexedStack(
          index: selectedTab,
          children: const [
            VenuesScreen(),
            MyBookingsScreen(),
            ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: selectedTab,
        onSelected: (index) {
          ref.read(selectedHomeTabProvider.notifier).state = index;
        },
        items: _tabs,
      ),
    );
  }

  Color _tabBackground(int tab) {
    return switch (tab) {
      0 => AppColors.primary,
      1 => const Color(0xFFF1F6F3),
      _ => AppColors.primary,
    };
  }
}
