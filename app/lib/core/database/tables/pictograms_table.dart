import 'package:drift/drift.dart';

@DataClassName('PictogramRow')
class Pictograms extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text().unique()();
  TextColumn get label => text()();
  TextColumn get category => text()();
  TextColumn get assetPath => text()();

  // Sinônimos separados por pipe: "beber|líquido|sede"
  TextColumn get synonyms => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
