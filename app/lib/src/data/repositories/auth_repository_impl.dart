import '../../domain/entities/models.dart';
import '../../domain/repositories/auth_repository.dart';
import '../quickslot_api.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api);

  final QuickSlotApi _api;

  @override
  void setAccessToken(String? token) => _api.setAccessToken(token);

  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) {
    return _api.login(username: username, password: password);
  }

  @override
  Future<AuthSession> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) {
    return _api.register(
      name: name,
      username: username,
      email: email,
      password: password,
    );
  }

  @override
  Future<AppUser> getMe() => _api.getMe();

  @override
  Future<void> logout() => _api.logout();
}
