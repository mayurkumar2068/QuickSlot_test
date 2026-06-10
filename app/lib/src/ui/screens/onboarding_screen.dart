import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../state/providers.dart';
import '../widgets/app_logo.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _slides =
      <({String title, String description, String image, bool roundedImage})>[
    (
      title: AppStrings.onboardingTitleOne,
      description: AppStrings.onboardingDescOne,
      image: AppAssets.onboardingGirlOne,
      roundedImage: false,
    ),
    (
      title: AppStrings.onboardingTitleTwo,
      description: AppStrings.onboardingDescTwo,
      image: AppAssets.onboardingGirlTwo,
      roundedImage: false,
    ),
    (
      title: AppStrings.onboardingTitleThree,
      description: AppStrings.onboardingDescThree,
      image: AppAssets.onboardingBookInstantly,
      roundedImage: true,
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  final isFirstSlide = index == 0;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: _OnboardingIllustration(
                              assetPath: slide.image,
                              rounded: slide.roundedImage,
                            ),
                          ),
                        ),
                        if (isFirstSlide) ...[
                          const AppLogo(
                            size: 34,
                            centered: true,
                            allGreen: true,
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          slide.description,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textMuted,
                                height: 1.45,
                              ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: index == _pageIndex ? 22 : 8,
                  height: 6,
                  decoration: BoxDecoration(
                    color: index == _pageIndex
                        ? AppColors.primary
                        : const Color(0xFFD8E5DC),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () async {
                    if (isLast) {
                      await _completeOnboarding();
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
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _completeOnboarding() async {
    await ref.read(onboardingControllerProvider.notifier).complete();
  }
}

class _OnboardingIllustration extends StatelessWidget {
  const _OnboardingIllustration({
    required this.assetPath,
    required this.rounded,
  });

  final String assetPath;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      assetPath,
      fit: rounded ? BoxFit.cover : BoxFit.contain,
      width: rounded ? double.infinity : null,
      height: rounded ? double.infinity : null,
      alignment: Alignment.center,
    );

    if (!rounded) {
      return image;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: image,
    );
  }
}
