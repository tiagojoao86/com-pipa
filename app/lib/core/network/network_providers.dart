import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'token_store.dart';

const _kDefinedApiUrl = String.fromEnvironment('PIPA_API_URL');

/// Endereço do backend, ex.: `--dart-define=PIPA_API_URL=http://10.0.2.2:8088`.
/// Vazio = modo desenvolvimento offline, sem login nem sync. Na web o app roda
/// dentro do portal, então a API é a própria origem da página.
final kApiUrl = kIsWeb && _kDefinedApiUrl.isEmpty
    ? Uri.base.origin
    : _kDefinedApiUrl;

final apiConfiguredProvider = Provider<bool>((ref) => kApiUrl.isNotEmpty);

/// Carregado em main.dart (leitura assíncrona do armazenamento seguro).
final tokenStoreProvider = Provider<TokenStore>((ref) {
  throw UnimplementedError('TokenStore não inicializado');
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(baseUrl: kApiUrl, tokens: ref.watch(tokenStoreProvider));
});
