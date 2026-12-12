import 'package:drift/drift.dart';
import 'pages_table.dart';

@DataClassName('ButtonRow')
class Buttons extends Table {
  TextColumn get id => text()();
  TextColumn get pageId =>
      text().references(Pages, #id, onDelete: KeyAction.cascade)();
  IntColumn get subPageIndex => integer().withDefault(const Constant(0))();
  IntColumn get gridRow => integer()();
  IntColumn get gridCol => integer()();
  TextColumn get textDisplay => text()();
  TextColumn get textTts => text().nullable()();
  TextColumn get imageRef => text().nullable()();
  IntColumn get bgColor => integer().nullable()();
  IntColumn get borderColor => integer().nullable()();
  BoolColumn get actionVocalize => boolean().withDefault(const Constant(true))();
  TextColumn get actionNavigateToPageId => text().nullable()();

  /// Tocar abre o popup com o verbo conjugado
  BoolColumn get conjugateVerb =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
