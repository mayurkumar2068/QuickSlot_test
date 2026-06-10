import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../widgets/app_logo.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF1B1F22),
      body: SafeArea(
        child: Column(
          children: [
            Spacer(flex: 3),
            AppLogo(size: 64, centered: true, allGreen: true),
            Spacer(flex: 4),
            SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
