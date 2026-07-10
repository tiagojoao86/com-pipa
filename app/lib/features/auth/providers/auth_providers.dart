import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../data/repositories/supabase_auth_repository.dart';
import '../domain/entities/auth_user.dart';
import '../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

// Initialized in main.dart and overridden in ProviderContainer
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

// true when SUPABASE_URL dart-define is set; overridden in main.dart
final supabaseConfiguredProvider = Provider<bool>((ref) => false);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository();
});

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    repository: ref.watch(authRepositoryProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    supabaseConfigured: ref.watch(supabaseConfiguredProvider),
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final SharedPreferences _prefs;
  final bool _supabaseConfigured;
  StreamSubscription<AuthUser?>? _subscription;

  static const _nicknameKey = 'device_nickname';

  AuthNotifier({
    required this._repository,
    required this._prefs,
    required this._supabaseConfigured,
  }) : super(const AuthState.loading()) {
    _init();
  }

  Future<void> _init() async {
    if (!_supabaseConfigured) {
      // Supabase not configured: modo desenvolvimento sem auth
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
      state = AuthState.authenticated(email: user.email, nickname: nickname.trim());
    }
  }

  Future<void> signOut() async {
    await _prefs.remove(_nicknameKey);
    await _repository.signOut();
  }

  static String friendlyError(Object error) {
    if (error is AuthException) {
      return switch (error.message) {
        'User already registered' => 'Este e-mail já está cadastrado.',
        'Invalid login credentials' => 'E-mail ou senha incorretos.',
        'Email not confirmed' => 'Verifique seu e-mail para confirmar o cadastro.',
        'Password should be at least 6 characters' =>
          'A senha deve ter pelo menos 6 caracteres.',
        _ => error.message,
      };
    }
    return 'Erro inesperado. Tente novamente.';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
