import 'dart:convert';
import 'dart:js_interop';

import 'package:http/http.dart' as http;

import '../network/token_store.dart';

@JS('document.cookie')
external String get _documentCookie;

String? _xsrfToken() {
  for (final part in _documentCookie.split(';')) {
    final cookie = part.trim();
    if (cookie.startsWith('XSRF-TOKEN=')) {
      return Uri.decodeComponent(cookie.substring('XSRF-TOKEN='.length));
    }
  }
  return null;
}

/// Troca a sessão do portal (cookie) por tokens do app, sem pedir a senha:
/// `POST /auth/session/token`, com o CSRF que o portal já usa. Null se o
/// navegador não estiver logado no portal.
Future<({StoredSession session, String nickname})?> sessionFromPortal(
  String origin,
) async {
  try {
    var xsrf = _xsrfToken();
    if (xsrf == null) {
      await http.get(Uri.parse('$origin/api/v1/auth/csrf'));
      xsrf = _xsrfToken();
    }
    final res = await http.post(
      Uri.parse('$origin/api/v1/auth/session/token'),
      headers: {'X-XSRF-TOKEN': ?xsrf},
    );
    if (res.statusCode != 200) return null;
    final token = jsonDecode(res.body) as Map<String, dynamic>;
    final access = token['accessToken'] as String;
    final meRes = await http.get(
      Uri.parse('$origin/api/v1/me'),
      headers: {'Authorization': 'Bearer $access'},
    );
    if (meRes.statusCode != 200) return null;
    final me = jsonDecode(meRes.body) as Map<String, dynamic>;
    final email = me['email'] as String;
    return (
      session: StoredSession(
        userId: me['id'] as String,
        email: email,
        accessToken: access,
        refreshToken: token['refreshToken'] as String,
      ),
      nickname: (me['nickname'] ?? me['name'] ?? email) as String,
    );
  } on http.ClientException {
    return null;
  }
}
