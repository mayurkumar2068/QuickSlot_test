import '../../core/constants/app_strings.dart';

class AuthValidationResult {
  const AuthValidationResult._({this.errorMessage});

  final String? errorMessage;

  bool get isValid => errorMessage == null;

  const AuthValidationResult.valid() : this._();

  const AuthValidationResult.invalid(String message) : this._(errorMessage: message);
}

class AuthValidator {
  const AuthValidator._();

  static AuthValidationResult validateLogin({
    required String username,
    required String password,
  }) {
    if (username.trim().isEmpty || password.trim().isEmpty) {
      return const AuthValidationResult.invalid(AppStrings.loginInvalidInput);
    }
    return const AuthValidationResult.valid();
  }

  static AuthValidationResult validateRegister({
    required String name,
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    if (name.trim().isEmpty ||
        username.trim().isEmpty ||
        email.trim().isEmpty ||
        password.trim().isEmpty) {
      return const AuthValidationResult.invalid(AppStrings.registerInvalidInput);
    }
    if (password != confirmPassword) {
      return const AuthValidationResult.invalid(
        AppStrings.passwordMismatchMessage,
      );
    }
    return const AuthValidationResult.valid();
  }
}
