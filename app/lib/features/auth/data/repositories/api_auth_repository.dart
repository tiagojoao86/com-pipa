import 'dart:async';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/token_store.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Login no backend PIPA — mesma conta do portal web.
class ApiAuthRepository implements AuthRepository {
  final ApiClient _api;
  final TokenStore _tokens;
  final _changes = StreamController<AuthUser?>.broadcast();
  StreamSubscription<void>? _expiredSub;

  static const _deviceName = 'Tablet PIPA';

  ApiAuthRepository(this._api, this._tokens) {
    _expiredSub = _api.sessionExpired.listen((_) => _changes.add(null));
  }

  @override
  AuthUser? get currentUser {
    final s = _tokens.session;
    return s == null ? null : AuthUser(id: s.userId, email: s.email);
  }

  @override
  Stream<AuthUser?> get authStateChanges => _changes.stream;

  @override
  Future<void> signUp({required String email, required String password}) async {
    await _api.postPublic('/auth/register', {
      'email': email,
      'password': password,
    });
    await signIn(email: email, password: password);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final token =
        await _api.postPublic('/auth/token', {
              'email': email,
              'password': password,
              'deviceName': _deviceName,
            })
            as Map<String, dynamic>;
    final access = token['accessToken'] as String;
    final me = await _api.getWithToken('/me', access) as Map<String, dynamic>;

    await _tokens.save(
      StoredSession(
        userId: me['id'] as String,
        email: me['email'] as String,
        accessToken: access,
        refreshToken: token['refreshToken'] as String,
      ),
    );
    _changes.add(currentUser);
  }

  @override
  Future<void> signOut() async {
    final s = _tokens.session;
    if (s != null) {
      try {
        await _api.postPublic('/auth/token/revoke', {
          'refreshToken': s.refreshToken,
        });
      } on ApiException {
        // Offline: o token expira sozinho no servidor (30 dias)
      }
    }
    await _tokens.clear();
    _changes.add(null);
  }

  @override
  Future<void> deleteAccount(String password) async {
    await _api.delete('/me', body: {'password': password});
    // O servidor já apagou os tokens desta conta
    await _tokens.clear();
  }

  void dispose() {
    _expiredSub?.cancel();
    _changes.close();
  }
}
