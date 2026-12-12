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

/// Desvincula o conteúdo local da conta (sair da conta / usar sem conta): as
/// pranchas ficam no tablet, sem sincronizar. Definido em main.dart (evita que
/// auth dependa da feature de sync).
final detachLocalDataProvider = Provider<Future<void> Function()>((ref) {
  return () async {};
});

/// Apaga as pranchas e o vínculo com a conta deste tablet (conta excluída).
/// Definido em main.dart, como [detachLocalDataProvider].
final clearLocalDataProvider = Provider<Future<void> Function()>((ref) {
  return () async {};
});

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    repository: ref.watch(authRepositoryProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    apiConfigured: ref.watch(apiConfiguredProvider),
    detachLocalData: ref.watch(detachLocalDataProvider),
    clearLocalData: ref.watch(clearLocalDataProvider),
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final SharedPreferences _prefs;
  final bool _apiConfigured;
  final Future<void> Function() _detachLocalData;
  final Future<void> Function() _clearLocalData;
  StreamSubscription<AuthUser?>? _subscription;

  static const _nicknameKey = 'device_nickname';
  static const _guestKey = 'guest_mode';

  AuthNotifier({
    required this._repository,
    required this._prefs,
    required this._apiConfigured,
    required this._detachLocalData,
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
      state = _prefs.getBool(_guestKey) == true
          ? const AuthState.guest()
          : const AuthState.unauthenticated();
    } else {
      _prefs.remove(_guestKey);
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

  /// Usar o app sem conta (tela inicial).
  Future<void> continueAsGuest() async {
    await _detachLocalData();
    await _prefs.setBool(_guestKey, true);
    state = const AuthState.guest();
  }

  /// Sai da conta e volta ao modo sem conta. As pranchas ficam no tablet,
  /// ou, com [clearDevice], saem só dele (continuam na conta e no portal).
  Future<void> signOut({bool clearDevice = false}) async {
    await _prefs.remove(_nicknameKey);
    await _prefs.setBool(_guestKey, true);
    await (clearDevice ? _clearLocalData() : _detachLocalData());
    await _repository.signOut();
    state = const AuthState.guest();
  }

  /// Exclui a conta. As pranchas dela já foram apagadas para todos no
  /// servidor, então saem também deste tablet, que volta ao modo sem conta
  /// (com a prancha inicial).
  Future<void> deleteAccount(String password) async {
    await _repository.deleteAccount(password);
    await _prefs.remove(_nicknameKey);
    await _prefs.setBool(_guestKey, true);
    await _clearLocalData();
    state = const AuthState.guest();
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
