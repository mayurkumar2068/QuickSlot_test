import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dialogs.dart';
import '../../domain/exceptions/api_exception.dart';
import '../../domain/validators/auth_validator.dart';
import '../../state/providers.dart';
import '../widgets/app_logo.dart';
import '../widgets/green_shell_header.dart';

enum _AuthStep { welcome, login, register }

class AuthFlowScreen extends ConsumerStatefulWidget {
  const AuthFlowScreen({super.key});

  @override
  ConsumerState<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends ConsumerState<AuthFlowScreen> {
  _AuthStep _step = _AuthStep.welcome;
  _AuthStep? _returnStep;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _openStep(_AuthStep step, {_AuthStep? returnTo}) {
    setState(() {
      _returnStep = returnTo ?? _step;
      _step = step;
    });
  }

  void _goBack() {
    setState(() {
      _step = switch (_step) {
        _AuthStep.login => _AuthStep.welcome,
        _AuthStep.register => _returnStep ?? _AuthStep.welcome,
        _ => _AuthStep.welcome,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: _step == _AuthStep.welcome
          ? AppColors.primary
          : Colors.white,
      body: switch (_step) {
        _AuthStep.welcome => _buildWelcome(context),
        _AuthStep.login => _buildLoginForm(context, isLoading),
        _AuthStep.register => _buildRegisterForm(context, isLoading),
      },
    );
  }

  Widget _buildWelcome(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const GreenShellHeader(
          title: AppStrings.appName,
          subtitle: AppStrings.welcomeTagline,
          watermarkIcon: Icons.sports_tennis_rounded,
        ),
        Expanded(
          child: GreenShellBody(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppLogo(size: 38, centered: true),
                  const SizedBox(height: 20),
                  Text(
                    '${AppStrings.welcomeBack} 👋',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Book your favorite sports slots in a snap.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 110,
                    height: 110,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFE8F6EC), Color(0xFFC8EBD4)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.sports_tennis_rounded,
                      size: 52,
                      color: AppColors.primary,
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      onPressed: () => _openStep(_AuthStep.login),
                      child: const Text(AppStrings.loginCta),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () =>
                          _openStep(_AuthStep.register, returnTo: _AuthStep.welcome),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: const Text(
                        AppStrings.registerCta,
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _handleDemoLogin,
                    child: const Text(AppStrings.continueAsGuest),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm(BuildContext context, bool isLoading) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AuthBackButton(onPressed: _goBack),
            const SizedBox(height: 8),
            _AuthHeader(
              title: AppStrings.loginTitle,
              subtitle: AppStrings.loginSubtitle,
            ),
            const SizedBox(height: 24),
            _field(
              controller: _usernameController,
              label: AppStrings.usernameLabel,
              hint: AppStrings.usernameHint,
              suffix: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _passwordController,
              label: AppStrings.passwordLabel,
              hint: AppStrings.passwordHint,
              obscure: _obscurePassword,
              onToggleObscure: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  AppDialogs.showMessage(
                    context: context,
                    message:
                        'Use demo credentials or register a new account.',
                  );
                },
                child: const Text(AppStrings.forgotPassword),
              ),
            ),
            const SizedBox(height: 4),
            _primaryButton(
              label: AppStrings.loginCta,
              isLoading: isLoading,
              onPressed: _handleLogin,
            ),
            const SizedBox(height: 12),
            _footerSwitch(
              prompt: AppStrings.registerPrompt,
              action: AppStrings.registerPromptCta,
              onTap: () => _openStep(_AuthStep.register, returnTo: _AuthStep.login),
            ),
            const SizedBox(height: 16),
            const _OrDivider(),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: isLoading ? null : _handleDemoLogin,
                icon: const Icon(Icons.person_outline_rounded, size: 18),
                label: const Text(AppStrings.continueAsGuest),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterForm(BuildContext context, bool isLoading) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AuthBackButton(onPressed: _goBack),
            const SizedBox(height: 8),
            const _AuthHeader(
              title: AppStrings.registerTitle,
              subtitle: AppStrings.registerSubtitle,
            ),
            const SizedBox(height: 24),
            _field(
              controller: _usernameController,
              label: AppStrings.usernameLabel,
              hint: AppStrings.usernameHint,
              suffix: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _nameController,
              label: AppStrings.nameLabel,
              hint: AppStrings.nameHint,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _emailController,
              label: AppStrings.emailLabel,
              hint: AppStrings.emailHint,
              suffix: Icons.mail_outline_rounded,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _passwordController,
              label: AppStrings.passwordLabel,
              hint: 'Create password',
              obscure: _obscurePassword,
              onToggleObscure: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            const SizedBox(height: 14),
            _field(
              controller: _confirmPasswordController,
              label: AppStrings.confirmPasswordLabel,
              hint: AppStrings.confirmPasswordHint,
              obscure: _obscureConfirmPassword,
              onToggleObscure: () => setState(
                () => _obscureConfirmPassword = !_obscureConfirmPassword,
              ),
            ),
            const SizedBox(height: 20),
            _primaryButton(
              label: AppStrings.registerCta,
              isLoading: isLoading,
              onPressed: _handleRegister,
            ),
            const SizedBox(height: 12),
            _footerSwitch(
              prompt: AppStrings.loginPrompt,
              action: AppStrings.loginPromptCta,
              onTap: () => _openStep(_AuthStep.login, returnTo: _AuthStep.welcome),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    IconData? suffix,
    bool obscure = false,
    VoidCallback? onToggleObscure,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: onToggleObscure != null
            ? IconButton(
                onPressed: onToggleObscure,
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              )
            : (suffix == null
                  ? null
                  : Icon(suffix, size: 20, color: AppColors.textMuted)),
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 50,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label),
      ),
    );
  }

  Widget _footerSwitch({
    required String prompt,
    required String action,
    required VoidCallback onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(prompt, style: const TextStyle(color: AppColors.textMuted)),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }

  Future<void> _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final validation = AuthValidator.validateLogin(
      username: username,
      password: password,
    );
    if (!validation.isValid) {
      AppDialogs.showMessage(
        context: context,
        message: validation.errorMessage!,
        isError: true,
      );
      return;
    }
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(username: username, password: password);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppDialogs.showMessage(
        context: context,
        message: error.message,
        isError: true,
      );
    }
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final validation = AuthValidator.validateRegister(
      name: name,
      username: username,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );
    if (!validation.isValid) {
      AppDialogs.showMessage(
        context: context,
        message: validation.errorMessage!,
        isError: true,
      );
      return;
    }
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            name: name,
            username: username,
            email: email,
            password: password,
          );
    } on ApiException catch (error) {
      if (!mounted) return;
      AppDialogs.showMessage(
        context: context,
        message: error.message,
        isError: true,
      );
    }
  }

  Future<void> _handleDemoLogin() async {
    _usernameController.text = AppStrings.demoLoginUsername;
    _passwordController.text = AppStrings.demoLoginPassword;
    await _handleLogin();
  }
}

class _AuthBackButton extends StatelessWidget {
  const _AuthBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: const Color(0xFFF7FAF8),
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.04),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.arrow_back_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                SizedBox(width: 6),
                Text(
                  'Back',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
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

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textMuted,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: AppColors.border)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text('or', style: TextStyle(color: AppColors.textMuted)),
        ),
        Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }
}
