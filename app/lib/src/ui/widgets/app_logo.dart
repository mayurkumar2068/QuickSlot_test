import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 56,
    this.showText = true,
    this.centered = false,
    this.allGreen = false,
  });

  final double size;
  final bool showText;
  final bool centered;
  final bool allGreen;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment:
          centered ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        Container(
          width: size * 0.85,
          height: size * 0.85,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.access_time_rounded,
            size: size * 0.55,
            color: AppColors.primary,
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 8),
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                fontSize: size * 0.62,
              ),
              children: allGreen
                  ? const [
                      TextSpan(
                        text: 'QuickSlot',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ]
                  : const [
                      TextSpan(
                        text: 'Quick',
                        style: TextStyle(color: Color(0xFF1F2A22)),
                      ),
                      TextSpan(
                        text: 'Slot',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ],
            ),
          ),
        ],
      ],
    );

    if (centered) {
      return Center(child: content);
    }
    return content;
  }
}
