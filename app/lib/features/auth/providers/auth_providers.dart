import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/network_providers.dart';
import '../data/repositories/api_auth_repository.dart';
import '../domain/entities/auth_user.dart';
import '../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

// Initialized in main.dart and overridden in ProviderContainer
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repo = ApiAuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStoreProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// Apaga o conteúdo local no logout. Definido em main.dart (evita que auth
/// dependa da feature de sync).
final clearLocalDataProvider = Provider<Future<void> Function()>((ref) {
  return () async {};
});

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    repository: ref.watch(authRepositoryProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    apiConfigured: ref.watch(apiConfiguredProvider),
    clearLocalData: ref.watch(clearLocalDataProvider),
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final SharedPreferences _prefs;
  final bool _apiConfigured;
  final Future<void> Function() _clearLocalData;
  StreamSubscription<AuthUser?>? _subscription;

  static const _nicknameKey = 'device_nickname';

  AuthNotifier({
    required this._repository,
    required this._prefs,
    required this._apiConfigured,
    required this._clearLocalData,
  }) : super(const AuthState.loading()) {
    _init();
  }

  Future<void> _init() async {
    if (!_apiConfigured) {
      // PIPA_API_URL não definido: modo desenvolvimento sem auth
      if (kDebugMode) {
        state = const AuthState.authenticated(
          email: 'dev@pipa.local',
          nickname: 'Desenvolvimento',
        );
      } else {
        state = const AuthState.unauthenticated();
      }
      return;
    }

    // Resolve estado inicial a partir da sessão existente
    _onAuthChange(_repository.currentUser);

    // Escuta mudanças subsequentes (login, logout, expiração de token)
    _subscription = _repository.authStateChanges.listen(_onAuthChange);
  }

  void _onAuthChange(AuthUser? user) {
    if (user == null) {
      state = const AuthState.unauthenticated();
    } else {
      final nickname = _prefs.getString(_nicknameKey);
      if (nickname != null) {
        state = AuthState.authenticated(email: user.email, nickname: nickname);
      } else {
        state = AuthState.needsNickname(user.email);
      }
    }
  }

  Future<void> signUp(String email, String password) async {
    await _repository.signUp(email: email, password: password);
  }

  Future<void> signIn(String email, String password) async {
    await _repository.signIn(email: email, password: password);
  }

  Future<void> setNickname(String nickname) async {
    await _prefs.setString(_nicknameKey, nickname.trim());
    final user = _repository.currentUser;
    if (user != null) {
      state = AuthState.authenticated(
        email: user.email,
        nickname: nickname.trim(),
      );
    }
  }

  /// Sai da conta e apaga as pranchas deste tablet (elas continuam na conta
  /// e voltam no próximo login).
  Future<void> signOut() async {
    await _prefs.remove(_nicknameKey);
    await _repository.signOut();
    await _clearLocalData();
  }

  /// O backend já devolve mensagens prontas em português.
  static String friendlyError(Object error) {
    if (error is ApiException) return error.message;
    return 'Erro inesperado. Tente novamente.';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
