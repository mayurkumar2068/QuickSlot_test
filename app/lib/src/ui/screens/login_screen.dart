import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dialogs.dart';
import '../../data/quickslot_api.dart';
import '../../state/providers.dart';
import '../widgets/app_logo.dart';
import '../widgets/common_widgets.dart' show AiBackground, GlassCard;

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      body: AiBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const AppLogo(),
                const SizedBox(height: 12),
                Text(
                  AppStrings.appTagline,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.black87),
                ),
                const SizedBox(height: 18),
                GlassCard(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isRegisterMode
                            ? AppStrings.registerTitle
                            : AppStrings.loginTitle,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isRegisterMode
                            ? AppStrings.registerSubtitle
                            : AppStrings.loginSubtitle,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                      ),
                      const SizedBox(height: 14),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment<bool>(
                            value: false,
                            label: Text(AppStrings.loginTitle),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            label: Text(AppStrings.registerTitle),
                          ),
                        ],
                        selected: {_isRegisterMode},
                        onSelectionChanged: (value) {
                          setState(() => _isRegisterMode = value.first);
                        },
                      ),
                      const SizedBox(height: 14),
                      if (_isRegisterMode) ...[
                        TextField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: AppStrings.nameLabel,
                            hintText: AppStrings.nameHint,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _usernameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: AppStrings.usernameLabel,
                          hintText: AppStrings.usernameHint,
                        ),
                      ),
                      if (_isRegisterMode) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: AppStrings.emailLabel,
                            hintText: AppStrings.emailHint,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        textInputAction: _isRegisterMode
                            ? TextInputAction.next
                            : TextInputAction.done,
                        onSubmitted: (_) => _isRegisterMode
                            ? _handleRegister()
                            : _handleLogin(),
                        decoration: const InputDecoration(
                          labelText: AppStrings.passwordLabel,
                          hintText: AppStrings.passwordHint,
                        ),
                      ),
                      if (_isRegisterMode) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _confirmPasswordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _handleRegister(),
                          decoration: const InputDecoration(
                            labelText: AppStrings.confirmPasswordLabel,
                            hintText: AppStrings.confirmPasswordHint,
                          ),
                        ),
                      ],
                      if (!_isRegisterMode)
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
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: isLoading
                              ? null
                              : (_isRegisterMode
                                    ? _handleRegister
                                    : _handleLogin),
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _isRegisterMode
                                      ? AppStrings.registerCta
                                      : AppStrings.loginCta,
                                ),
                        ),
                      ),
                      if (!_isRegisterMode) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: isLoading ? null : _handleDemoLogin,
                            icon: const Icon(Icons.person_outline_rounded),
                            label: const Text(AppStrings.continueAsDemo),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isRegisterMode
                                ? AppStrings.loginPrompt
                                : AppStrings.registerPrompt,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.black54),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(
                                () => _isRegisterMode = !_isRegisterMode,
                              );
                            },
                            child: Text(
                              _isRegisterMode
                                  ? AppStrings.loginPromptCta
                                  : AppStrings.registerPromptCta,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const GlassCard(
                  padding: EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.demoCredentialsSubtitle,
                          style: TextStyle(color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    if (username.isEmpty || password.isEmpty) {
      AppDialogs.showMessage(
        context: context,
        message: AppStrings.loginInvalidInput,
        isError: true,
      );
      return;
    }

    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(username: username, password: password);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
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
    if (name.isEmpty || username.isEmpty || email.isEmpty || password.isEmpty) {
      AppDialogs.showMessage(
        context: context,
        message: AppStrings.registerInvalidInput,
        isError: true,
      );
      return;
    }
    if (password != confirmPassword) {
      AppDialogs.showMessage(
        context: context,
        message: AppStrings.passwordMismatchMessage,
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
      if (!mounted) {
        return;
      }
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
