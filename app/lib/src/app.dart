import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_strings.dart';
import 'core/theme.dart';
import 'state/providers.dart';
import 'ui/screens/home_shell_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/widgets/common_widgets.dart';

class QuickSlotApp extends ConsumerWidget {
  const QuickSlotApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final selectedUser = authState.user;
    final hasSeenOnboarding = ref.watch(onboardingControllerProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: AppTheme.darkTheme(),
      home: !hasSeenOnboarding
          ? const OnboardingScreen()
          : !authState.initialized
          ? const Scaffold(
              body: AiBackground(
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          : selectedUser == null
          ? const LoginScreen()
          : const HomeShellScreen(),
    );
  }
}
