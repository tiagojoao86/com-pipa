import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'token_store.dart';

/// Endereço do backend, ex.: `--dart-define=PIPA_API_URL=http://10.0.2.2:8088`.
/// Vazio = modo desenvolvimento offline, sem login nem sync.
const kApiUrl = String.fromEnvironment('PIPA_API_URL');

final apiConfiguredProvider = Provider<bool>((ref) => kApiUrl.isNotEmpty);

/// Carregado em main.dart (leitura assíncrona do armazenamento seguro).
final tokenStoreProvider = Provider<TokenStore>((ref) {
  throw UnimplementedError('TokenStore não inicializado');
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(baseUrl: kApiUrl, tokens: ref.watch(tokenStoreProvider));
});
