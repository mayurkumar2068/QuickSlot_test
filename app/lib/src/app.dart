import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_strings.dart';
import 'core/theme.dart';
import 'state/providers.dart';
import 'ui/screens/auth_flow_screen.dart';
import 'ui/screens/home_shell_screen.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/splash_screen.dart';

class QuickSlotApp extends ConsumerWidget {
  const QuickSlotApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: AppTheme.lightTheme(),
      home: const _EntryGate(),
    );
  }
}

class _EntryGate extends ConsumerStatefulWidget {
  const _EntryGate();

  @override
  ConsumerState<_EntryGate> createState() => _EntryGateState();
}

class _EntryGateState extends ConsumerState<_EntryGate> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final hasSeenOnboarding = ref.watch(onboardingControllerProvider);

    if (_showSplash) {
      return const SplashScreen();
    }
    if (!hasSeenOnboarding) {
      return const OnboardingScreen();
    }
    if (!authState.initialized) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (authState.user == null) {
      return const AuthFlowScreen();
    }
    return const HomeShellScreen();
  }
}
