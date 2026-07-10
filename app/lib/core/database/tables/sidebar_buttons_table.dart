import 'package:drift/drift.dart';
import 'boards_table.dart';

@DataClassName('SidebarButtonRow')
class SidebarButtons extends Table {
  TextColumn get id => text()();
  TextColumn get boardId =>
      text().references(Boards, #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer()();
  TextColumn get textDisplay => text()();
  TextColumn get textTts => text().nullable()();
  TextColumn get imageRef => text().nullable()();
  IntColumn get bgColor => integer().nullable()();
  IntColumn get borderColor => integer().nullable()();
  BoolColumn get actionVocalize => boolean().withDefault(const Constant(true))();
  TextColumn get actionNavigateToPageId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
