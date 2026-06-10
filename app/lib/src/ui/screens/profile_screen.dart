import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/constants/app_meta.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dialogs.dart';
import '../../state/providers.dart';
import '../widgets/app_logo.dart';
import '../widgets/green_shell_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GreenShellHeader(
          title: AppStrings.profileTab,
          subtitle: AppStrings.profileSubtitle,
          watermarkIcon: Icons.person_rounded,
        ),
        Expanded(
          child: GreenShellBody(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ProfileHeroCard(
                    name: user.name,
                    username: user.username,
                    email: user.email,
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle(title: AppStrings.accountSectionTitle),
                  const SizedBox(height: 10),
                  _InfoTile(
                    icon: Icons.badge_outlined,
                    label: AppStrings.nameLabel,
                    value: user.name,
                  ),
                  const SizedBox(height: 8),
                  _InfoTile(
                    icon: Icons.alternate_email_rounded,
                    label: AppStrings.usernameLabel,
                    value: user.username,
                  ),
                  const SizedBox(height: 8),
                  _InfoTile(
                    icon: Icons.mail_outline_rounded,
                    label: AppStrings.emailLabel,
                    value: user.email,
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle(title: AppStrings.appSectionTitle),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FCFA),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        AppLogo(size: 30, showText: true),
                        Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppMeta.versionLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              AppStrings.appTagline,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _InfoTile(
                    icon: Icons.info_outline_rounded,
                    label: AppStrings.appVersionLabel,
                    value: AppMeta.versionLabel,
                  ),
                  const SizedBox(height: 8),
                  _InfoTile(
                    icon: Icons.layers_outlined,
                    label: AppStrings.buildNumberLabel,
                    value: AppMeta.buildNumber,
                  ),
                  const SizedBox(height: 8),
                  _InfoTile(
                    icon: Icons.cloud_outlined,
                    label: AppStrings.environmentLabel,
                    value: AppEnvironment.appEnvName,
                  ),
                  const SizedBox(height: 8),
                  _InfoTile(
                    icon: Icons.link_rounded,
                    label: AppStrings.apiBaseUrlLabel,
                    value: AppConfig.apiBaseUrl,
                    compact: true,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () => _handleLogout(context, ref),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text(AppStrings.logoutConfirmCta),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFC62828),
                        side: const BorderSide(color: Color(0xFFE8B4B4)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final shouldLogout = await AppDialogs.confirm(
      context: context,
      title: AppStrings.logoutConfirmTitle,
      description: AppStrings.logoutConfirmDescription,
      confirmText: AppStrings.logoutConfirmCta,
    );
    if (!shouldLogout) {
      return;
    }
    await signOut(ref);
    ref.invalidate(bookingsProvider);
    ref.invalidate(venuesProvider);
    ref.read(selectedHomeTabProvider.notifier).state = 0;
  }
}

class _ProfileHeroCard extends StatelessWidget {
  const _ProfileHeroCard({
    required this.name,
    required this.username,
    required this.email,
  });

  final String name;
  final String username;
  final String email;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE8F6EC), Color(0xFFD4F0DC)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '@$username',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: compact ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 12 : 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: compact ? 1.35 : 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
