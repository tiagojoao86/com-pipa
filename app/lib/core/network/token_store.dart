import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Sessão do app na API: tokens + identificação da conta.
class StoredSession {
  final String userId;
  final String email;
  final String accessToken;
  final String refreshToken;

  const StoredSession({
    required this.userId,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
  });
}

/// Guarda a sessão no armazenamento seguro do sistema (Keystore no Android).
/// Mantém uma cópia em memória para leitura síncrona — chamar [load] no início.
class TokenStore {
  static const _kUserId = 'pipa_user_id';
  static const _kEmail = 'pipa_email';
  static const _kAccess = 'pipa_access_token';
  static const _kRefresh = 'pipa_refresh_token';

  final FlutterSecureStorage _storage;
  StoredSession? _session;

  TokenStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  StoredSession? get session => _session;

  Future<void> load() async {
    try {
      final values = await _storage.readAll();
      final userId = values[_kUserId];
      final email = values[_kEmail];
      final access = values[_kAccess];
      final refresh = values[_kRefresh];
      if (userId != null &&
          email != null &&
          access != null &&
          refresh != null) {
        _session = StoredSession(
          userId: userId,
          email: email,
          accessToken: access,
          refreshToken: refresh,
        );
      }
    } catch (_) {
      // Keystore corrompido (ex.: backup restaurado em outro aparelho): começa deslogado
      await clear();
    }
  }

  Future<void> save(StoredSession session) async {
    _session = session;
    await _storage.write(key: _kUserId, value: session.userId);
    await _storage.write(key: _kEmail, value: session.email);
    await _storage.write(key: _kAccess, value: session.accessToken);
    await _storage.write(key: _kRefresh, value: session.refreshToken);
  }

  Future<void> clear() async {
    _session = null;
    for (final key in [_kUserId, _kEmail, _kAccess, _kRefresh]) {
      await _storage.delete(key: key);
    }
  }
}
