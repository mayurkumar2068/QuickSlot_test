import '../entities/models.dart';

abstract class AuthRepository {
  void setAccessToken(String? token);

  Future<AuthSession> login({
    required String username,
    required String password,
  });

  Future<AuthSession> register({
    required String name,
    required String username,
    required String email,
    required String password,
  });

  Future<AppUser> getMe();

  Future<void> logout();
}
