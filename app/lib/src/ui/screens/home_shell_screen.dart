import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/app_dialogs.dart';
import '../../state/providers.dart';
import '../widgets/common_widgets.dart';
import 'my_bookings_screen.dart';
import 'venues_screen.dart';

class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedUser = ref.watch(authUserProvider)!;
    final selectedTab = ref.watch(selectedHomeTabProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppStrings.appName),
            Text(
              '${AppStrings.hiPrefix}, ${selectedUser.name}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () async {
              final shouldLogout = await AppDialogs.confirm(
                context: context,
                title: AppStrings.logoutConfirmTitle,
                description: AppStrings.logoutConfirmDescription,
                confirmText: AppStrings.logoutConfirmCta,
              );
              if (!shouldLogout) {
                return;
              }
              await ref.read(authControllerProvider.notifier).logout();
              ref.invalidate(bookingsProvider);
              ref.invalidate(venuesProvider);
              ref.read(selectedHomeTabProvider.notifier).state = 0;
            },
            icon: const Icon(Icons.logout_rounded),
            tooltip: AppStrings.logoutTooltip,
          ),
        ],
      ),
      body: AiBackground(
        child: IndexedStack(
          index: selectedTab,
          children: const [VenuesScreen(), MyBookingsScreen()],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          ref.read(selectedHomeTabProvider.notifier).state = index;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.stadium_outlined),
            selectedIcon: Icon(Icons.stadium),
            label: AppStrings.venuesTab,
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: AppStrings.bookingsTab,
          ),
        ],
      ),
    );
  }
}
