import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/storage_keys.dart';
import '../domain/entities/models.dart';
import '../domain/exceptions/api_exception.dart';
import '../domain/repositories/auth_repository.dart';
import 'app_providers.dart';
import 'repository_providers.dart';

class AuthState {
  const AuthState({
    required this.initialized,
    required this.isLoading,
    this.user,
    this.accessToken,
  });

  final bool initialized;
  final bool isLoading;
  final AppUser? user;
  final String? accessToken;

  AuthState copyWith({
    bool? initialized,
    bool? isLoading,
    AppUser? user,
    String? accessToken,
    bool clearUser = false,
    bool clearToken = false,
  }) {
    return AuthState(
      initialized: initialized ?? this.initialized,
      isLoading: isLoading ?? this.isLoading,
      user: clearUser ? null : (user ?? this.user),
      accessToken: clearToken ? null : (accessToken ?? this.accessToken),
    );
  }

  static const AuthState initial = AuthState(
    initialized: false,
    isLoading: false,
  );
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository, this._prefs) : super(AuthState.initial) {
    unawaited(_restoreSession());
  }

  final AuthRepository _repository;
  final SharedPreferences _prefs;

  Future<void> _restoreSession() async {
    final token = _prefs.getString(StorageKeys.accessToken);
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        initialized: true,
        clearUser: true,
        clearToken: true,
      );
      return;
    }
    _repository.setAccessToken(token);
    try {
      final user = await _repository.getMe();
      state = state.copyWith(initialized: true, user: user, accessToken: token);
    } on ApiException {
      await logout();
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final session = await _repository.login(
        username: username,
        password: password,
      );
      _repository.setAccessToken(session.accessToken);
      await _prefs.setString(StorageKeys.accessToken, session.accessToken);
      state = state.copyWith(
        isLoading: false,
        initialized: true,
        user: session.user,
        accessToken: session.accessToken,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final session = await _repository.register(
        name: name,
        username: username,
        email: email,
        password: password,
      );
      _repository.setAccessToken(session.accessToken);
      await _prefs.setString(StorageKeys.accessToken, session.accessToken);
      state = state.copyWith(
        isLoading: false,
        initialized: true,
        user: session.user,
        accessToken: session.accessToken,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } on ApiException {
      // No-op: local signout must still happen.
    }
    _repository.setAccessToken(null);
    await _prefs.remove(StorageKeys.accessToken);
    state = state.copyWith(
      initialized: true,
      isLoading: false,
      clearUser: true,
      clearToken: true,
    );
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    final repository = ref.watch(authRepositoryProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    return AuthController(repository, prefs);
  },
);

final authUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authControllerProvider).user;
});

class OnboardingController extends StateNotifier<bool> {
  OnboardingController(this._prefs)
    : super(_prefs.getBool(StorageKeys.onboardingSeen) ?? false);

  final SharedPreferences _prefs;

  Future<void> complete() async {
    await _prefs.setBool(StorageKeys.onboardingSeen, true);
    state = true;
  }

  Future<void> reset() async {
    await _prefs.remove(StorageKeys.onboardingSeen);
    state = false;
  }
}

final onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, bool>((ref) {
      final prefs = ref.watch(sharedPreferencesProvider);
      return OnboardingController(prefs);
    });

Future<void> signOut(WidgetRef ref) async {
  await ref.read(authControllerProvider.notifier).logout();
  await ref.read(onboardingControllerProvider.notifier).reset();
}
