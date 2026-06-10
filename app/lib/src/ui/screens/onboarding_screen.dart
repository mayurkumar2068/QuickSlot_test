import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../state/providers.dart';
import '../widgets/app_logo.dart';
import '../widgets/common_widgets.dart' show AiBackground;

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _slides = <(String, String, IconData)>[
    (
      AppStrings.onboardingTitleOne,
      AppStrings.onboardingDescOne,
      Icons.sports_tennis_rounded,
    ),
    (
      AppStrings.onboardingTitleTwo,
      AppStrings.onboardingDescTwo,
      Icons.calendar_month_rounded,
    ),
    (
      AppStrings.onboardingTitleThree,
      AppStrings.onboardingDescThree,
      Icons.stadium_rounded,
    ),
    (
      AppStrings.onboardingTitleFour,
      AppStrings.onboardingDescFour,
      Icons.groups_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _slides.length - 1;
    return Scaffold(
      body: AiBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const AppLogo(),
                    TextButton(
                      onPressed: () async {
                        await ref
                            .read(onboardingControllerProvider.notifier)
                            .complete();
                      },
                      child: const Text('Skip'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) =>
                        setState(() => _pageIndex = index),
                    itemBuilder: (context, index) {
                      final (title, description, icon) = _slides[index];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Spacer(),
                            _OnboardingArt(icon: icon),
                            const SizedBox(height: 24),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              description,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.black54),
                            ),
                            const Spacer(),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: index == _pageIndex ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: index == _pageIndex
                            ? Theme.of(context).colorScheme.primary
                            : Colors.black12,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      if (isLast) {
                        await ref
                            .read(onboardingControllerProvider.notifier)
                            .complete();
                        return;
                      }
                      await _pageController.nextPage(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                      );
                    },
                    child: Text(
                      isLast
                          ? AppStrings.onboardingStart
                          : AppStrings.onboardingNext,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingArt extends StatelessWidget {
  const _OnboardingArt({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      height: 180,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF2FBF5), Color(0xFFE1F4E8)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 18,
            child: Container(
              width: 134,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          CircleAvatar(
            radius: 42,
            backgroundColor: Colors.white,
            child: Icon(icon, size: 44, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
