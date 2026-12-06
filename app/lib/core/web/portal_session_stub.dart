import '../network/token_store.dart';

/// Fora da web não existe portal em volta: o login é pela tela do app.
Future<({StoredSession session, String nickname})?> sessionFromPortal(
  String origin,
) async => null;
