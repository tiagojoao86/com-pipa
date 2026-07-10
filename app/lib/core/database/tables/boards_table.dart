import 'package:drift/drift.dart';

@DataClassName('BoardRow')
class Boards extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get defaultLayoutRows => integer().withDefault(const Constant(4))();
  IntColumn get defaultLayoutCols => integer().withDefault(const Constant(4))();
  BoolColumn get showActivityBar => boolean().withDefault(const Constant(true))();
  BoolColumn get showSidebar => boolean().withDefault(const Constant(true))();
  IntColumn get sidebarRows => integer().withDefault(const Constant(4))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
