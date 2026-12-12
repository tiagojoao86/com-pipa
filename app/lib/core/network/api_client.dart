import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'token_store.dart';

/// Erro da API. [message] já vem pronta para o usuário (campo `detail` do
/// problem+json do backend). [statusCode] 0 = sem conexão.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  bool get isNetwork => statusCode == 0;
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Cliente HTTP da API PIPA (`/api/v1`).
///
/// Envia o access token (JWT, 15 min) e, ao receber 401, renova uma única vez
/// com o refresh token — chamadas simultâneas aguardam a mesma renovação.
/// Se a renovação falhar, a sessão é apagada e [sessionExpired] é emitido.
class ApiClient {
  final String baseUrl;
  final TokenStore tokens;
  final http.Client _http;
  final _sessionExpired = StreamController<void>.broadcast();
  Future<bool>? _refreshing;

  static const _timeout = Duration(seconds: 30);

  ApiClient({required this.baseUrl, required this.tokens, http.Client? client})
    : _http = client ?? http.Client();

  Stream<void> get sessionExpired => _sessionExpired.stream;

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$base/api/v1$path').replace(queryParameters: query);
  }

  // ── Requisições autenticadas ────────────────────────────────

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final res = await _authed((h) => _http.get(_uri(path, query), headers: h));
    return _decode(res);
  }

  Future<dynamic> post(String path, [Object? body]) async {
    final res = await _authed(
      (h) => _http.post(
        _uri(path),
        headers: {...h, 'Content-Type': 'application/json'},
        body: body == null ? null : jsonEncode(body),
      ),
    );
    return _decode(res);
  }

  Future<dynamic> patch(String path, Object body) async {
    final res = await _authed(
      (h) => _http.patch(
        _uri(path),
        headers: {...h, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
    return _decode(res);
  }

  Future<void> delete(String path, {Object? body}) async {
    final res = await _authed(
      (h) => _http.delete(
        _uri(path),
        headers: body == null ? h : {...h, 'Content-Type': 'application/json'},
        body: body == null ? null : jsonEncode(body),
      ),
    );
    _decode(res);
  }

  Future<Uint8List> getBytes(String path) async {
    final res = await _authed((h) => _http.get(_uri(path), headers: h));
    if (res.statusCode >= 400) throw _error(res);
    return res.bodyBytes;
  }

  Future<dynamic> uploadFile(
    String path,
    String field,
    Uint8List bytes,
    String filename,
  ) async {
    final res = await _authed((h) async {
      final req = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll(h)
        ..files.add(
          http.MultipartFile.fromBytes(field, bytes, filename: filename),
        );
      return http.Response.fromStream(await _http.send(req));
    });
    return _decode(res);
  }

  // ── Requisições sem autenticação (login/cadastro/renovação) ─

  Future<dynamic> postPublic(String path, Object body) async {
    final res = await _send(
      () => _http.post(
        _uri(path),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ),
    );
    return _decode(res);
  }

  /// GET autenticado com um access token explícito (usado logo após o login,
  /// antes de a sessão ser gravada).
  Future<dynamic> getWithToken(String path, String accessToken) async {
    final res = await _send(
      () => _http.get(
        _uri(path),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      ),
    );
    return _decode(res);
  }

  // ── Internos ────────────────────────────────────────────────

  Future<http.Response> _authed(
    Future<http.Response> Function(Map<String, String> headers) send,
  ) async {
    final session = tokens.session;
    if (session == null) {
      throw const ApiException(401, 'Sessão expirada. Entre novamente.');
    }

    var res = await _send(() => send(_headers(session.accessToken)));
    if (res.statusCode != 401) return res;

    // Access token vencido: renova e tenta de novo uma vez
    final renewed = await _refreshOnce(session.refreshToken);
    final current = tokens.session;
    if (!renewed || current == null) {
      throw const ApiException(401, 'Sessão expirada. Entre novamente.');
    }
    res = await _send(() => send(_headers(current.accessToken)));
    return res;
  }

  Map<String, String> _headers(String accessToken) => {
    'Authorization': 'Bearer $accessToken',
    'Accept': 'application/json',
  };

  Future<bool> _refreshOnce(String usedRefreshToken) {
    // Outra chamada já renovou enquanto esta esperava
    final current = tokens.session;
    if (current != null && current.refreshToken != usedRefreshToken) {
      return Future.value(true);
    }
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final session = tokens.session;
    if (session == null) return false;
    try {
      final json =
          await postPublic('/auth/token/refresh', {
                'refreshToken': session.refreshToken,
              })
              as Map<String, dynamic>;
      await tokens.save(
        StoredSession(
          userId: session.userId,
          email: session.email,
          accessToken: json['accessToken'] as String,
          refreshToken: json['refreshToken'] as String,
        ),
      );
      return true;
    } on ApiException catch (e) {
      if (e.isNetwork) rethrow; // sem rede: mantém a sessão para tentar depois
      await tokens.clear();
      _sessionExpired.add(null);
      return false;
    }
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on SocketException {
      throw const ApiException(0, 'Sem conexão com o servidor.');
    } on TimeoutException {
      throw const ApiException(0, 'O servidor demorou para responder.');
    } on http.ClientException {
      throw const ApiException(0, 'Sem conexão com o servidor.');
    }
  }

  dynamic _decode(http.Response res) {
    if (res.statusCode >= 400) throw _error(res);
    if (res.bodyBytes.isEmpty) return null;
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  ApiException _error(http.Response res) {
    String? detail;
    try {
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (body is Map<String, dynamic>) detail = body['detail'] as String?;
    } catch (_) {
      // corpo não é JSON (ex.: 502 do nginx)
    }
    final fallback = switch (res.statusCode) {
      401 => 'Sessão expirada. Entre novamente.',
      403 => 'Você não tem permissão para esta ação.',
      404 => 'Não encontrado.',
      429 => 'Muitas tentativas. Aguarde alguns minutos.',
      >= 500 => 'O servidor está indisponível. Tente novamente em instantes.',
      _ => 'Erro inesperado (${res.statusCode}).',
    };
    return ApiException(res.statusCode, detail ?? fallback);
  }
}
