import 'package:flutter/material.dart';

class GreenShellHeader extends StatelessWidget {
  const GreenShellHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.watermarkIcon = Icons.sports_tennis_rounded,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final IconData watermarkIcon;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      height: 132 + topPadding,
      padding: EdgeInsets.fromLTRB(20, topPadding + 10, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF179C46),
            Color(0xFF2EAE57),
            Color(0xFF5EC687),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            bottom: 8,
            child: Icon(
              watermarkIcon,
              size: 72,
              color: Colors.white.withValues(alpha: 0.18),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ],
      ),
    );
  }
}

class GreenShellBody extends StatelessWidget {
  const GreenShellBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -24),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: child,
      ),
    );
  }
}
