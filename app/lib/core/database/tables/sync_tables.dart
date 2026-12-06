import 'package:drift/drift.dart';

/// Alterações locais ainda não enviadas ao servidor.
///
/// Uma linha por registro (a última operação vence): várias edições do mesmo
/// botão antes do sync viram um único envio, com o estado atual da linha.
@DataClassName('OutboxRow')
class Outbox extends Table {
  /// board | page | button | sidebarButton
  TextColumn get entity => text()();
  TextColumn get entityId => text()();

  /// upsert | delete
  TextColumn get op => text()();

  /// Prancha do registro — necessária para exclusões (a linha já não existe)
  TextColumn get boardId => text()();

  /// Contador crescente a cada enfileiramento. O sync só remove da fila a
  /// entrada que enviou: se o registro for editado durante o envio, o seq
  /// muda e a nova edição continua na fila. (DateTime no Drift tem precisão
  /// de segundos, insuficiente para isso.)
  IntColumn get seq => integer()();
  DateTimeColumn get queuedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {entity, entityId};
}

/// Estado do sync (cursor do pull, conta dona dos dados locais).
@DataClassName('SyncMetaRow')
class SyncMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
