import 'package:drift/drift.dart';
import 'boards_table.dart';

@DataClassName('PageRow')
class Pages extends Table {
  TextColumn get id => text()();
  TextColumn get boardId =>
      text().references(Boards, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  IntColumn get sortOrder => integer()();
  IntColumn get bgColor => integer().withDefault(const Constant(0xFFFFFFFF))();
  TextColumn get coverImageRef => text().nullable()();
  IntColumn get layoutRows => integer().nullable()();
  IntColumn get layoutCols => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
