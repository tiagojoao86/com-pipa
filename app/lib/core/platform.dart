/// Em que ambiente o app foi compilado. Decidido na compilação
/// (`--dart-define`), então o que não se aplica sai do código final.
///
/// - Tablet/celular: o padrão.
/// - Portal: versão web aberta dentro do portal (app/tool/build_web.sh passa
///   `PIPA_PORTAL=true`). Conta, PIN, sync, troca de prancha e arquivos
///   `.pipa` ficam com o portal.
///
/// Para limitações técnicas do navegador (sem dart:io, banco em
/// WebAssembly...) use `kIsWeb`; para regras de produto do portal, [kInPortal].
library;

const kInPortal = bool.fromEnvironment('PIPA_PORTAL');

/// Id da conta logada no portal, definido em main.dart antes de abrir o banco:
/// cada conta tem o seu banco local no navegador (quem usa o mesmo navegador
/// depois não vê nem mistura as pranchas da anterior).
String? portalAccountId;
