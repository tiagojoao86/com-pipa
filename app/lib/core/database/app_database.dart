import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';
import 'seeders/pictogram_seeds.dart';
import 'tables/boards_table.dart';
import 'tables/buttons_table.dart';
import 'tables/pages_table.dart';
import 'tables/pictograms_table.dart';
import 'tables/sidebar_buttons_table.dart';

part 'app_database.g.dart';

const _uuid = Uuid();

@DriftDatabase(tables: [Boards, Pages, Buttons, SidebarButtons, Pictograms])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedPictograms();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(pictograms);
            await _seedPictograms();
          }
          if (from < 3) {
            await m.addColumn(boards, boards.sidebarRows);
          }
        },
      );

  Future<void> _seedPictograms() async {
    await batch((b) {
      b.insertAll(
        pictograms,
        kPictogramSeeds.map(
          (s) => PictogramsCompanion.insert(
            id: _uuid.v4(),
            slug: s.$1,
            label: s.$2,
            category: s.$3,
            assetPath: s.$4,
            synonyms: Value(s.$5),
          ),
        ),
      );
    });
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'pipa_db');
  }
}
